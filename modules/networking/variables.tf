variable "resource_group_name" {
  description = "CAF-compliant Azure Resource Group name."
  type        = string
}

variable "location" {
  description = "Azure region for Landing Zone deployment."
  type        = string
}

variable "vnet_name" {
  description = "Virtual Network name."
  type        = string
}

variable "address_space" {
  description = "CIDR address space for the Virtual Network."
  type        = list(string)
}

variable "subnets" {
  description = "Map of subnet names to address prefixes."
  type = map(object({
    address_prefix = string
  }))
}

variable "tags" {
  description = "Mandatory governance tags."
  type        = map(string)
  default     = {}
}
