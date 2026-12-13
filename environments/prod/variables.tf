variable "location" {
  description = "Azure region for production environment."
  type        = string
  default     = "East Asia"
}

variable "allowed_ingress_cidr" {
  description = "WAF / Edge CIDR permitted to hit production web subnet."
  type        = string
}

variable "ssh_public_key" {
  description = "SSH public key for VM login."
  type        = string
}

variable "key_vault_name" {
  description = "Globally unique Key Vault name for production."
  type        = string
}
