# Layer 30, one region (docs/spec/aws.md section 4). The organisation CloudTrail and the Config
# aggregator come from Control Tower (00-bootstrap) and land in sec-log-archive; this layer adds
# the regional log archive for flow, DNS and access logs, and Amazon Security Lake.

module "tags" {
  source      = "../../../../modules/shared/tags"
  app         = "plat"
  owner       = "plat-owners"
  cost_centre = "cc-1000"
  environment = "prod"
  data_class  = "confidential"
  criticality = "critical"
  commit      = var.commit
}

data "terraform_remote_state" "bootstrap" {
  backend = "s3"
  config = {
    bucket       = var.state_bucket
    key          = "platform/aws/00-bootstrap.tfstate"
    region       = var.home_region
    use_lockfile = true
  }
}

locals {
  log_archive      = data.terraform_remote_state.bootstrap.outputs.core_account_ids["sec-log-archive"]
  org_id           = data.terraform_remote_state.bootstrap.outputs.organization_id
  meta_store_role  = "arn:aws:iam::${local.log_archive}:role/AmazonSecurityLakeMetaStoreManagerV2"
  replication_role = "arn:aws:iam::${local.log_archive}:role/AmazonSecurityLakeS3ReplicationRole"

  # Sentinel's OIDC provider is global: Sydney creates it unless one exists, and the other regions use it.
  sentinel_provider = "arn:aws:iam::${local.log_archive}:oidc-provider/sts.windows.net/33e01921-4d64-4f8c-a055-5bdaffd5e33d/"
  sentinel = var.sentinel == null ? null : merge(var.sentinel, {
    oidc_provider_arn = var.sentinel.oidc_provider_arn != null || local.create_global ? var.sentinel.oidc_provider_arn : local.sentinel_provider
  })
}

resource "aws_iam_role" "meta_store" {
  count = local.create_global ? 1 : 0
  name  = "AmazonSecurityLakeMetaStoreManagerV2"
  assume_role_policy = jsonencode({
    Version   = "2012-10-17"
    Statement = [{ Effect = "Allow", Principal = { Service = "lambda.amazonaws.com" }, Action = "sts:AssumeRole" }]
  })
}

resource "aws_iam_role_policy_attachment" "meta_store" {
  count      = local.create_global ? 1 : 0
  role       = aws_iam_role.meta_store[0].name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonSecurityLakeMetastoreManager"
}

resource "aws_iam_role" "replication" {
  count = local.create_global ? 1 : 0
  name  = "AmazonSecurityLakeS3ReplicationRole"
  assume_role_policy = jsonencode({
    Version   = "2012-10-17"
    Statement = [{ Effect = "Allow", Principal = { Service = "s3.amazonaws.com" }, Action = "sts:AssumeRole" }]
  })
}

module "log_archive" {
  source                      = "../../../../modules/aws/log-archive-region"
  account_id                  = local.log_archive
  region                      = local.region
  region_code                 = local.region_code
  org_id                      = local.org_id
  meta_store_manager_role_arn = local.meta_store_role
  replicate_to                = local.replicate_to
  replication_role_arn        = length(local.replicate_to) > 0 ? local.replication_role : null
  guardduty_account_id        = var.guardduty_export ? data.terraform_remote_state.bootstrap.outputs.core_account_ids["sec-security-tooling"] : null
  sentinel                    = local.sentinel
  central_for_regions         = local.central_for
  depends_on                  = [aws_iam_role_policy_attachment.meta_store]
}
