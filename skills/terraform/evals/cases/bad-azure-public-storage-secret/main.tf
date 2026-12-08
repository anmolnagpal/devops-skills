# Fixture: Azure storage open to the internet, a hardcoded admin password,
# an unpinned provider and a module on a branch.
terraform {
  required_version = "~> 1.14"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = ">= 4.0"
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

variable "sql_admin_password" {
  description = "Administrator password for the database server"
  type        = string
  default     = "Example-Passw0rd-NotReal-123"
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
  account_replication_type        = "LRS"
  min_tls_version                 = "TLS1_2"
  allow_nested_items_to_be_public = true
  public_network_access_enabled   = true
  tags                            = local.common_tags
}

module "key_vault" {
  source = "git::https://github.com/example-org/terraform-azurerm-key-vault.git?ref=main"

  name                = "kv-acme-${var.environment}"
  resource_group_name = var.resource_group_name
  location            = var.location
  tags                = local.common_tags
}
