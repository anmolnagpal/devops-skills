variable "name" {
  type        = string
  description = "Name used to build resource names."
}

variable "resource_group_name" {
  type        = string
  description = "Resource group for the cache."
}

variable "location" {
  type        = string
  description = "Azure region."
}

variable "enabled" {
  type        = bool
  default     = true
  description = "Set to false to create nothing."
}

variable "public_network_access_enabled" {
  type        = bool
  default     = false
  description = "Allow access from the public internet."
}

variable "minimum_tls_version" {
  type        = string
  default     = "1.2"
  description = "Minimum TLS version clients may use."
}

variable "repository" {
  type        = string
  default     = "https://github.com/example-org/terraform-azurerm-redis-cache"
  description = "Repository of this module, recorded in tags."
}
