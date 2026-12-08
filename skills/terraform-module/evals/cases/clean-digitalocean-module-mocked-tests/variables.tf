variable "name" {
  type        = string
  description = "Bucket name."
}

variable "enabled" {
  type        = bool
  default     = true
  description = "Set to false to create nothing."
}

variable "acl" {
  type        = string
  default     = "private"
  description = "Canned ACL for the bucket."
}

variable "region" {
  type        = string
  description = "Region or location."
}
