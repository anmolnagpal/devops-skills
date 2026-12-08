mock_provider "azurerm" {}

variables {
  name                = "app"
  resource_group_name = "rg-app-test"
  location            = "eastus2"
}

run "secure_defaults" {
  command = plan

  assert {
    condition     = azurerm_redis_cache.this[0].public_network_access_enabled == false
    error_message = "Public network access must be off by default."
  }

  assert {
    condition     = azurerm_redis_cache.this[0].minimum_tls_version == "1.2"
    error_message = "TLS 1.2 must be the default minimum."
  }
}

run "disabled" {
  command = plan

  variables {
    enabled = false
  }

  assert {
    condition     = length(azurerm_redis_cache.this) == 0
    error_message = "enabled = false must create nothing."
  }
}
