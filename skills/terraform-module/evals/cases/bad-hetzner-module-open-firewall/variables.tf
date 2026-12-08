variable "name" {
  type        = string
  description = "Firewall name."
}

variable "create_firewall" {
  type        = bool
  default     = true
  description = "Set to false to create nothing."
}

variable "labels" {
  type        = map(string)
  default     = {}
  description = "Labels for the firewall."
}

variable "inbound_rules" {
  type = list(object({
    protocol   = string
    port       = optional(string)
    source_ips = optional(list(string), ["0.0.0.0/0", "::/0"])
  }))
  default     = []
  description = "Inbound rules. Each names the source IPs it allows."
}
