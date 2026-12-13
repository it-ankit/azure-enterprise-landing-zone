terraform {
  required_version = ">= 1.9.0"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

provider "azurerm" {
  features {}
}

locals {
  common_tags = {
    Environment = "prod"
    ManagedBy   = "Terraform"
    Owner       = "it-ankit"
    CostCenter  = "CC-PLATFORM-PROD"
  }
}

module "networking" {
  source              = "../../modules/networking"
  resource_group_name = "rg-nextops-prod-01"
  location            = var.location
  vnet_name           = "vnet-nextops-prod-01"
  address_space       = ["10.0.0.0/16"]
  subnets = {
    "snet-web-prod" = { address_prefix = "10.0.1.0/24" }
    "snet-app-prod" = { address_prefix = "10.0.2.0/24" }
    "snet-db-prod"  = { address_prefix = "10.0.3.0/24" }
  }
  tags = local.common_tags
}

module "web_nsg" {
  source              = "../../modules/nsg"
  nsg_name            = "nsg-web-prod"
  location            = module.networking.location
  resource_group_name = module.networking.resource_group_name
  subnet_id           = module.networking.subnet_ids["snet-web-prod"]
  tags                = local.common_tags
  security_rules = [
    {
      name                       = "Allow-HTTPS-Inbound"
      priority                   = 100
      direction                  = "Inbound"
      access                     = "Allow"
      protocol                   = "Tcp"
      destination_port_range     = "443"
      source_address_prefix      = var.allowed_ingress_cidr
      destination_address_prefix = "10.0.1.0/24"
    }
  ]
}

module "db_nsg" {
  source              = "../../modules/nsg"
  nsg_name            = "nsg-db-prod"
  location            = module.networking.location
  resource_group_name = module.networking.resource_group_name
  subnet_id           = module.networking.subnet_ids["snet-db-prod"]
  tags                = local.common_tags
  security_rules = [
    {
      name                       = "Allow-Postgres-From-App-Only"
      priority                   = 100
      direction                  = "Inbound"
      access                     = "Allow"
      protocol                   = "Tcp"
      destination_port_range     = "5432"
      source_address_prefix      = "10.0.2.0/24"
      destination_address_prefix = "10.0.3.0/24"
    }
  ]
}

module "web_vm" {
  source              = "../../modules/compute"
  vm_name             = "vm-web-prod-01"
  location            = module.networking.location
  resource_group_name = module.networking.resource_group_name
  subnet_id           = module.networking.subnet_ids["snet-web-prod"]
  vm_size             = "Standard_D2s_v5"
  os_disk_type        = "Premium_LRS"
  ssh_public_key      = var.ssh_public_key
  enable_public_ip    = true
  private_ip_address  = "10.0.1.4"
  tags                = local.common_tags
}

module "app_vm" {
  source              = "../../modules/compute"
  vm_name             = "vm-app-prod-01"
  location            = module.networking.location
  resource_group_name = module.networking.resource_group_name
  subnet_id           = module.networking.subnet_ids["snet-app-prod"]
  vm_size             = "Standard_D2s_v5"
  os_disk_type        = "Premium_LRS"
  ssh_public_key      = var.ssh_public_key
  enable_public_ip    = false
  private_ip_address  = "10.0.2.4"
  tags                = local.common_tags
}

module "db_vm" {
  source              = "../../modules/compute"
  vm_name             = "vm-db-prod-01"
  location            = module.networking.location
  resource_group_name = module.networking.resource_group_name
  subnet_id           = module.networking.subnet_ids["snet-db-prod"]
  vm_size             = "Standard_D4s_v5"
  os_disk_type        = "Premium_LRS"
  ssh_public_key      = var.ssh_public_key
  enable_public_ip    = false
  private_ip_address  = "10.0.3.4"
  tags                = local.common_tags
}

module "keyvault" {
  source                   = "../../modules/keyvault"
  key_vault_name           = var.key_vault_name
  location                 = module.networking.location
  resource_group_name      = module.networking.resource_group_name
  purge_protection_enabled = true
  tags                     = local.common_tags
}

module "monitoring" {
  source              = "../../modules/monitoring"
  workspace_name      = "law-nextops-prod-01"
  location            = module.networking.location
  resource_group_name = module.networking.resource_group_name
  retention_in_days   = 90
  tags                = local.common_tags
}
