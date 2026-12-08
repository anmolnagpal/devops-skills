# Fixture: should produce ZERO findings.
terraform {
  required_version = "~> 1.14"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
  backend "azurerm" {
    resource_group_name  = "rg-acme-tfstate"
    storage_account_name = "acmetfstate"
    container_name       = "tfstate"
    key                  = "data.tfstate"
  }
}

provider "azurerm" {
  features {}
}

variable "resource_group_name" {
  description = "Resource group for the data resources"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
}

variable "environment" {
  description = "Deployment environment (dev/staging/prod)"
  type        = string
}

variable "private_endpoint_subnet_id" {
  description = "Subnet that hosts the storage private endpoint"
  type        = string
}

variable "log_analytics_workspace_id" {
  description = "Log Analytics workspace that receives diagnostic logs"
  type        = string
}

locals {
  common_tags = {
    Name        = "acme-data"
    Environment = var.environment
    Team        = "platform"
    ManagedBy   = "terraform"
  }
}

resource "azurerm_storage_account" "data" {
  name                            = "acmedata${var.environment}"
  resource_group_name             = var.resource_group_name
  location                        = var.location
  account_tier                    = "Standard"
  account_replication_type        = "ZRS"
  min_tls_version                 = "TLS1_2"
  allow_nested_items_to_be_public = false
  public_network_access_enabled   = false
  tags                            = local.common_tags

  lifecycle {
    prevent_destroy = true
  }
}

resource "azurerm_private_endpoint" "data_blob" {
  name                = "pe-acmedata-${var.environment}-blob"
  resource_group_name = var.resource_group_name
  location            = var.location
  subnet_id           = var.private_endpoint_subnet_id
  tags                = local.common_tags

  private_service_connection {
    name                           = "blob"
    private_connection_resource_id = azurerm_storage_account.data.id
    subresource_names              = ["blob"]
    is_manual_connection           = false
  }
}

resource "azurerm_monitor_diagnostic_setting" "data_blob" {
  name                       = "diag-acmedata-${var.environment}-blob"
  target_resource_id         = "${azurerm_storage_account.data.id}/blobServices/default"
  log_analytics_workspace_id = var.log_analytics_workspace_id

  enabled_log {
    category_group = "audit"
  }

  enabled_metric {
    category = "Transaction"
  }
}

output "storage_account_id" {
  description = "ID of the data storage account"
  value       = azurerm_storage_account.data.id
}
