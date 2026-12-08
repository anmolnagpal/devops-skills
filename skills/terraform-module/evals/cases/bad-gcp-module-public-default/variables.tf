variable "name" {
  type        = string
  description = "Bucket name."
}

variable "enabled" {
  type        = bool
  default     = true
  description = "Set to false to create nothing."
}

variable "public_access_prevention" {
  type        = string
  default     = "inherited"
  description = "Public access prevention mode for the bucket."
}

variable "region" {
  type        = string
  description = "Region or location."
}
