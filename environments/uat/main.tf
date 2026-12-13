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
    Environment = "uat"
    ManagedBy   = "Terraform"
    Owner       = "it-ankit"
    CostCenter  = "CC-PLATFORM-UAT"
  }
}

module "networking" {
  source              = "../../modules/networking"
  resource_group_name = "rg-nextops-uat-01"
  location            = var.location
  vnet_name           = "vnet-nextops-uat-01"
  address_space       = ["10.20.0.0/16"]
  subnets = {
    "snet-web-uat" = { address_prefix = "10.20.1.0/24" }
    "snet-app-uat" = { address_prefix = "10.20.2.0/24" }
    "snet-db-uat"  = { address_prefix = "10.20.3.0/24" }
  }
  tags = local.common_tags
}

module "web_nsg" {
  source              = "../../modules/nsg"
  nsg_name            = "nsg-web-uat"
  location            = module.networking.location
  resource_group_name = module.networking.resource_group_name
  subnet_id           = module.networking.subnet_ids["snet-web-uat"]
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
      destination_address_prefix = "10.20.1.0/24"
    }
  ]
}

module "db_nsg" {
  source              = "../../modules/nsg"
  nsg_name            = "nsg-db-uat"
  location            = module.networking.location
  resource_group_name = module.networking.resource_group_name
  subnet_id           = module.networking.subnet_ids["snet-db-uat"]
  tags                = local.common_tags
  security_rules = [
    {
      name                       = "Allow-Postgres-From-App"
      priority                   = 100
      direction                  = "Inbound"
      access                     = "Allow"
      protocol                   = "Tcp"
      destination_port_range     = "5432"
      source_address_prefix      = "10.20.2.0/24"
      destination_address_prefix = "10.20.3.0/24"
    }
  ]
}

module "web_vm" {
  source              = "../../modules/compute"
  vm_name             = "vm-web-uat-01"
  location            = module.networking.location
  resource_group_name = module.networking.resource_group_name
  subnet_id           = module.networking.subnet_ids["snet-web-uat"]
  vm_size             = "Standard_B2als_v2"
  ssh_public_key      = var.ssh_public_key
  enable_public_ip    = true
  tags                = local.common_tags
}

module "db_vm" {
  source              = "../../modules/compute"
  vm_name             = "vm-db-uat-01"
  location            = module.networking.location
  resource_group_name = module.networking.resource_group_name
  subnet_id           = module.networking.subnet_ids["snet-db-uat"]
  vm_size             = "Standard_B2als_v2"
  ssh_public_key      = var.ssh_public_key
  enable_public_ip    = false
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
  workspace_name      = "law-nextops-uat-01"
  location            = module.networking.location
  resource_group_name = module.networking.resource_group_name
  retention_in_days   = 60
  tags                = local.common_tags
}
