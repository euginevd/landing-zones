terraform {
  required_version = ">= 1.17.3, < 1.18.0"
  required_providers {
    azapi = {
      source  = "Azure/azapi"
      version = "2.14.0"
    }
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "5.16.0"
    }
    github = {
      source  = "integrations/github"
      version = "6.13.0"
    }
  }
}
