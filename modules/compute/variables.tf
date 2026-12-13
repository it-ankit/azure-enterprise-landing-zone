variable "vm_name" {
  description = "Virtual Machine hostname."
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

variable "subnet_id" {
  description = "Target subnet ID."
  type        = string
}

variable "vm_size" {
  description = "Azure VM SKU."
  type        = string
  default     = "Standard_B2als_v2"
}

variable "os_disk_type" {
  description = "OS disk storage account type."
  type        = string
  default     = "Standard_LRS"
}

variable "admin_username" {
  description = "Linux admin username."
  type        = string
  default     = "azureuser"
}

variable "ssh_public_key" {
  description = "SSH public key string for passwordless login."
  type        = string
}

variable "enable_public_ip" {
  description = "Whether to attach a Standard Static Public IP."
  type        = bool
  default     = false
}

variable "private_ip_address" {
  description = "Optional static private IP address inside subnet."
  type        = string
  default     = null
}

variable "tags" {
  description = "Mandatory governance tags."
  type        = map(string)
  default     = {}
}
