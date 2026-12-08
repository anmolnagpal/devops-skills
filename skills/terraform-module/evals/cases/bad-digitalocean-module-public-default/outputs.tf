output "urn" {
  value       = digitalocean_spaces_bucket.this[0].urn
  description = "Bucket identifier."
}
