terraform {
  required_version = ">= 1.17.3, < 1.18.0"
  required_providers {
    alz = {
      source  = "Azure/alz"
      version = "0.22.2"
    }
    azapi = {
      source  = "Azure/azapi"
      version = "2.14.0"
    }
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "5.16.0"
    }
    azuread = {
      source  = "hashicorp/azuread"
      version = "3.10.0"
    }
    msgraph = {
      source  = "microsoft/msgraph"
      version = "0.6.0"
    }
    time = {
      source  = "hashicorp/time"
      version = "0.14.2"
    }
    random = {
      source  = "hashicorp/random"
      version = "3.9.1"
    }
  }
  backend "azurerm" {}
}
