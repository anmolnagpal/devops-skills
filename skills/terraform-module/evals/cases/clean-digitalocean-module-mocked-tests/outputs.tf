output "urn" {
  value       = try(digitalocean_spaces_bucket.this[0].urn, null)
  description = "Bucket identifier."
}
