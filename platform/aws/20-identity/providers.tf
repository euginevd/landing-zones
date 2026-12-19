# Management account: root access management and break-glass.
provider "aws" {
  region = var.home_region
  default_tags {
    tags = module.tags.tags
  }
}

# infra-identity: delegated admin for IAM Identity Center.
provider "aws" {
  alias  = "identity"
  region = var.home_region
  assume_role {
    role_arn = "arn:aws:iam::${local.account_ids["infra-identity"]}:role/AWSControlTowerExecution"
  }
  default_tags {
    tags = module.tags.tags
  }
}
