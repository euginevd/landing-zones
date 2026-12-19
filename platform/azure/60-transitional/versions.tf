terraform {
  required_version = ">= 1.17.3, < 1.18.0"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "5.16.0"
    }
  }
  backend "azurerm" {}
}
