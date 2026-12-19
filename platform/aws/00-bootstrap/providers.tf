provider "aws" {
  region = var.home_region
  default_tags {
    tags = module.tags.tags
  }
}
