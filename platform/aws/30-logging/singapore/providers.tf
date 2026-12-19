# sec-log-archive, in this folder's region.
provider "aws" {
  region = local.region
  assume_role {
    role_arn = "arn:aws:iam::${local.log_archive}:role/AWSControlTowerExecution"
  }
  default_tags {
    tags = module.tags.tags
  }
}
