variable "key_vault_name" {
  description = "Globally unique Azure Key Vault name."
  type        = string
}

variable "location" {
  description = "Azure region."
  type        = string
}

variable "resource_group_name" {
  description = "Resource group name."
  type        = string
}

variable "purge_protection_enabled" {
  description = "Enable purge protection to prevent permanent secret deletion."
  type        = bool
  default     = true
}

variable "public_network_access_enabled" {
  description = "Controls public network access to Key Vault."
  type        = bool
  default     = false
}

variable "tags" {
  description = "Mandatory governance tags."
  type        = map(string)
  default     = {}
}
