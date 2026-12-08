output "firewall_id" {
  value       = try(hcloud_firewall.this[0].id, null)
  description = "Firewall ID."
}
