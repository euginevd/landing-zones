# Management account: the StackSet that links every account to the observability sink.
provider "aws" {
  alias  = "management"
  region = local.region
  default_tags {
    tags = module.tags.tags
  }
}

# infra-observability: CloudWatch cross-account observability sink.
provider "aws" {
  alias  = "observability"
  region = local.region
  assume_role {
    role_arn = "arn:aws:iam::${local.observability}:role/AWSControlTowerExecution"
  }
  default_tags {
    tags = module.tags.tags
  }
}
