output "url" {
  value       = try(google_storage_bucket.this[0].url, null)
  description = "Bucket identifier."
}
