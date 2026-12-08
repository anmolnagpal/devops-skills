output "id" {
  value       = azurerm_redis_cache.this[0].id
  description = "ID of the Redis cache."
}

output "hostname" {
  value       = azurerm_redis_cache.this[0].hostname
  description = "Hostname of the Redis cache."
}
