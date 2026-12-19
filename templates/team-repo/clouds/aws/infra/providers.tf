variable "region" {
  type    = string
  default = "ap-southeast-2"
}

variable "permissions_boundary_arn" {
  description = "The account's permissions boundary, set by the pipeline from PERMISSIONS_BOUNDARY_ARN. Every role carries it."
  type        = string
}

variable "tags" {
  description = "Mandatory tags, set by the pipeline from repository variables."
  type        = map(string)
}

provider "aws" {
  region = var.region
  default_tags {
    tags = var.tags
  }
}
