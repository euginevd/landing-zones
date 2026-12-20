terraform {
  required_version = ">= 1.17.3, < 1.18.0"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "8.12.0"
    }
    github = {
      source  = "integrations/github"
      version = "6.13.0"
    }
  }
}
