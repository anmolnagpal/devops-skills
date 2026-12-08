provider "azurerm" {
  features {}
}

module "redis" {
  source              = "../.."
  name                = "app"
  resource_group_name = "rg-app-test"
  location            = "eastus2"
}
