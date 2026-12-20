terraform {
  required_version = ">= 1.17.3, < 1.18.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "6.75.0"
    }
    github = {
      source  = "integrations/github"
      version = "6.13.0"
    }
  }
}
