output "id" {
  value       = try(azurerm_redis_cache.this[0].id, null)
  description = "ID of the Redis cache."
}

output "hostname" {
  value       = try(azurerm_redis_cache.this[0].hostname, null)
  description = "Hostname of the Redis cache."
}
