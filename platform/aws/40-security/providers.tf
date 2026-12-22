# Management account: organisation policies.
provider "aws" {
  region = var.home_region
  default_tags {
    tags = module.tags.tags
  }
}

# sec-security-tooling: delegated admin for every security service.
provider "aws" {
  alias  = "security"
  region = var.home_region
  assume_role {
    role_arn = "arn:aws:iam::${local.account_ids["sec-security-tooling"]}:role/AWSControlTowerExecution"
  }
  default_tags {
    tags = module.tags.tags
  }
}

# sec-backup-vault: central vaults.
provider "aws" {
  alias  = "backup_vault"
  region = var.home_region
  assume_role {
    role_arn = "arn:aws:iam::${local.account_ids["sec-backup-vault"]}:role/AWSControlTowerExecution"
  }
  default_tags {
    tags = module.tags.tags
  }
}

# sec-backup-admin: AWS Backup delegated admin.
provider "aws" {
  alias  = "backup_admin"
  region = var.home_region
  assume_role {
    role_arn = "arn:aws:iam::${local.account_ids["sec-backup-admin"]}:role/AWSControlTowerExecution"
  }
  default_tags {
    tags = module.tags.tags
  }
}

# infra-ai-platform: org-wide Bedrock guardrail and the agent registry.
provider "aws" {
  alias  = "ai_platform"
  region = var.home_region
  assume_role {
    role_arn = "arn:aws:iam::${local.account_ids["infra-ai-platform"]}:role/AWSControlTowerExecution"
  }
  default_tags {
    tags = module.tags.tags
  }
}

# infra-shared-services: Private CA.
provider "aws" {
  alias  = "shared_services"
  region = var.home_region
  assume_role {
    role_arn = "arn:aws:iam::${local.account_ids["infra-shared-services"]}:role/AWSControlTowerExecution"
  }
  default_tags {
    tags = module.tags.tags
  }
}

# sec-recovery: clean restores land here, in Melbourne.
provider "aws" {
  alias  = "recovery"
  region = local.recovery_region
  assume_role {
    role_arn = "arn:aws:iam::${local.account_ids["sec-recovery"]}:role/AWSControlTowerExecution"
  }
  default_tags {
    tags = module.tags.tags
  }
}

# sec-forensics: incident evidence.
provider "aws" {
  alias  = "forensics"
  region = var.home_region
  assume_role {
    role_arn = "arn:aws:iam::${local.account_ids["sec-forensics"]}:role/AWSControlTowerExecution"
  }
  default_tags {
    tags = module.tags.tags
  }
}
