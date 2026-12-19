terraform {
  required_version = ">= 1.17.3, < 1.18.0"
  required_providers {
    azapi = {
      source  = "Azure/azapi"
      version = "2.14.0"
    }
    azuread = {
      source  = "hashicorp/azuread"
      version = "3.10.0"
    }
    msgraph = {
      source  = "microsoft/msgraph"
      version = "0.6.0"
    }
  }
}
