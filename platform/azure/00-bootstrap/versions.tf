terraform {
  required_version = ">= 1.17.3, < 1.18.0"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "5.16.0"
    }
  }
  # Run once by hand with local state, then migrate: terraform init -backend-config=backend.hcl -migrate-state
  backend "azurerm" {}
}
