resource "hcloud_firewall" "this" {
  count = var.create_firewall ? 1 : 0

  name   = var.name
  labels = var.labels

  dynamic "rule" {
    for_each = var.inbound_rules
    content {
      direction  = "in"
      protocol   = rule.value.protocol
      port       = rule.value.port
      source_ips = rule.value.source_ips
    }
  }
}
