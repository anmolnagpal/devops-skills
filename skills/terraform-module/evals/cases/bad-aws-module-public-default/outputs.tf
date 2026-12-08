output "id" {
  value       = aws_s3_bucket_public_access_block.this[0].bucket
  description = "Bucket identifier."
}
