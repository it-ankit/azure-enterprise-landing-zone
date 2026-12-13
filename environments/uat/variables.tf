variable "location" {
  description = "Azure region for uat environment."
  type        = string
  default     = "East Asia"
}

variable "allowed_ingress_cidr" {
  description = "Trusted CIDR allowed to reach UAT web tier."
  type        = string
}

variable "ssh_public_key" {
  description = "SSH public key for VM login."
  type        = string
}

variable "key_vault_name" {
  description = "Globally unique Key Vault name for UAT."
  type        = string
}
