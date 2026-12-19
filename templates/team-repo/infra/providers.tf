variable "region" {
  type    = string
  default = "ap-southeast-2"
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
