# Management account: IPAM and Firewall Manager delegation.
provider "aws" {
  region = local.region
  default_tags {
    tags = module.tags.tags
  }
}

provider "aws" {
  alias  = "network"
  region = local.region
  assume_role {
    role_arn = "arn:aws:iam::${local.network_account}:role/AWSControlTowerExecution"
  }
  default_tags {
    tags = module.tags.tags
  }
}

provider "aws" {
  alias  = "security"
  region = local.region
  assume_role {
    role_arn = "arn:aws:iam::${local.security_account}:role/AWSControlTowerExecution"
  }
  default_tags {
    tags = module.tags.tags
  }
}
