variable "nsg_name" {
  description = "Name of the Network Security Group."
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
  description = "Target subnet ID to associate with the NSG."
  type        = string
}

variable "security_rules" {
  description = "List of NSG rules enforcing least-privilege traffic."
  type = list(object({
    name                       = string
    priority                   = number
    direction                  = string
    access                     = string
    protocol                   = string
    destination_port_range     = string
    source_address_prefix      = string
    destination_address_prefix = string
  }))
}

variable "tags" {
  description = "Mandatory governance tags."
  type        = map(string)
  default     = {}
}
