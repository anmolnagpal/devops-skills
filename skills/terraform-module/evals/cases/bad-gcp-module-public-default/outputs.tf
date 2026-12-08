output "url" {
  value       = google_storage_bucket.this[0].url
  description = "Bucket identifier."
}
