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
    Environment = "dev"
    ManagedBy   = "Terraform"
    Owner       = "it-ankit"
    CostCenter  = "CC-PLATFORM-DEV"
  }
}

module "networking" {
  source              = "../../modules/networking"
  resource_group_name = "rg-nextops-dev-01"
  location            = var.location
  vnet_name           = "vnet-nextops-dev-01"
  address_space       = ["10.10.0.0/16"]
  subnets = {
    "snet-web-dev" = { address_prefix = "10.10.1.0/24" }
    "snet-app-dev" = { address_prefix = "10.10.2.0/24" }
    "snet-db-dev"  = { address_prefix = "10.10.3.0/24" }
  }
  tags = local.common_tags
}

module "web_nsg" {
  source              = "../../modules/nsg"
  nsg_name            = "nsg-web-dev"
  location            = module.networking.location
  resource_group_name = module.networking.resource_group_name
  subnet_id           = module.networking.subnet_ids["snet-web-dev"]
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
      destination_address_prefix = "10.10.1.0/24"
    },
    {
      name                       = "Allow-HTTP-Inbound"
      priority                   = 110
      direction                  = "Inbound"
      access                     = "Allow"
      protocol                   = "Tcp"
      destination_port_range     = "80"
      source_address_prefix      = var.allowed_ingress_cidr
      destination_address_prefix = "10.10.1.0/24"
    }
  ]
}

module "db_nsg" {
  source              = "../../modules/nsg"
  nsg_name            = "nsg-db-dev"
  location            = module.networking.location
  resource_group_name = module.networking.resource_group_name
  subnet_id           = module.networking.subnet_ids["snet-db-dev"]
  tags                = local.common_tags
  security_rules = [
    {
      name                       = "Allow-Postgres-From-Web-App"
      priority                   = 100
      direction                  = "Inbound"
      access                     = "Allow"
      protocol                   = "Tcp"
      destination_port_range     = "5432"
      source_address_prefix      = "10.10.1.0/24"
      destination_address_prefix = "10.10.3.0/24"
    }
  ]
}

module "web_vm" {
  source              = "../../modules/compute"
  vm_name             = "vm-web-dev-01"
  location            = module.networking.location
  resource_group_name = module.networking.resource_group_name
  subnet_id           = module.networking.subnet_ids["snet-web-dev"]
  vm_size             = "Standard_B2als_v2"
  ssh_public_key      = var.ssh_public_key
  enable_public_ip    = true
  tags                = local.common_tags
}

module "db_vm" {
  source              = "../../modules/compute"
  vm_name             = "vm-db-dev-01"
  location            = module.networking.location
  resource_group_name = module.networking.resource_group_name
  subnet_id           = module.networking.subnet_ids["snet-db-dev"]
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
  purge_protection_enabled = false
  tags                     = local.common_tags
}

module "monitoring" {
  source              = "../../modules/monitoring"
  workspace_name      = "law-nextops-dev-01"
  location            = module.networking.location
  resource_group_name = module.networking.resource_group_name
  retention_in_days   = 30
  tags                = local.common_tags
}
