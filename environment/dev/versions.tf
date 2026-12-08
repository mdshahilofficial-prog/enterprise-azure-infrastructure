terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = ">=5.0"
    }
  }
  backend "azurerm" {
    resource_group_name  = "rg-eai-tfstate-cin-001"
    storage_account_name = "steaifstate001"
    container_name       = "tfstate"
    key                  = "devenv.terraform.state"
  }
}