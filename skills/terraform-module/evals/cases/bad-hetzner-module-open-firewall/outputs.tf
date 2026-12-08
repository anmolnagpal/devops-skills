output "firewall_id" {
  value       = hcloud_firewall.this[0].id
  description = "Firewall ID."
}
