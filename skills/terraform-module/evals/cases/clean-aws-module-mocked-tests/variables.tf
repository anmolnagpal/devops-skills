variable "name" {
  type        = string
  description = "Bucket name."
}

variable "enabled" {
  type        = bool
  default     = true
  description = "Set to false to create nothing."
}

variable "block_public_access" {
  type        = bool
  default     = true
  description = "Block all public access to the bucket."
}
