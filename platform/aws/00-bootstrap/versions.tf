terraform {
  required_version = ">= 1.17.3, < 1.18.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "6.75.0"
    }
  }
  # Run once by hand with local state, then migrate: terraform init -backend-config=backend.hcl -migrate-state
  backend "s3" {}
}
