# Shared workload base: runs in the team's account; baselines it, adds its backup vault, VPC, DR and boundary, and wires up the repo.

locals {
  aws_regions = { sydney = "ap-southeast-2", melbourne = "ap-southeast-4", singapore = "ap-southeast-1" }
  aws_region  = local.aws_regions[var.region]
  primary     = var.region == var.regions[0]
  kms_key_arn = var.account_level && local.primary ? module.baseline[0].kms_key_arn : data.aws_kms_alias.workload[0].target_key_arn

  # Decommissioning: step 2 strips the repo's roles and detaches the network; after the hold the VPC goes, returning its range to IPAM.
  retiring = var.decommission != null
  closing  = local.retiring ? timecmp(plantimestamp(), timeadd("${var.decommission}T00:00:00Z", "${var.hold_days * 24}h")) >= 0 : false

  account_id   = data.aws_caller_identity.this.account_id
  region_codes = { sydney = "syd", melbourne = "mel", singapore = "sgp" }
  log_regions  = { sydney = "syd", melbourne = "mel", singapore = "syd" } # Singapore has no log archive, so its logs go to Sydney (decision 0084).
  log_bucket   = "lz-log-archive-${local.log_regions[var.region]}-${data.terraform_remote_state.bootstrap.outputs.core_account_ids["sec-log-archive"]}"
}

module "baseline" {
  count             = var.account_level ? 1 : 0
  source            = "../../../../modules/aws/account-baseline"
  name              = var.account_name
  github_repository = "${var.github_owner}/${var.repo}"
  environment       = var.environment
  regions           = [for r in var.regions : local.aws_regions[r]]
  retired           = local.retiring
}

data "aws_kms_alias" "workload" {
  count  = var.account_level && local.primary ? 0 : 1
  region = local.aws_region
  name   = "alias/${var.account_name}"
}

resource "aws_iam_role" "backup" {
  count = var.account_level ? 1 : 0
  name  = "AWSBackupDefaultServiceRole"
  path  = "/service-role/"
  assume_role_policy = jsonencode({
    Version   = "2012-10-17"
    Statement = [{ Effect = "Allow", Principal = { Service = "backup.amazonaws.com" }, Action = "sts:AssumeRole" }]
  })
}

resource "aws_iam_role_policy_attachment" "backup" {
  for_each   = var.account_level ? toset(["AWSBackupServiceRolePolicyForBackup", "AWSBackupServiceRolePolicyForRestores"]) : toset([])
  role       = aws_iam_role.backup[0].name
  policy_arn = "arn:aws:iam::aws:policy/service-role/${each.value}"
}

# The org backup policy writes to lz-local in every account and region, then copies centrally.
resource "aws_backup_vault" "local" {
  region      = local.aws_region
  name        = "lz-local"
  kms_key_arn = local.kms_key_arn
}

module "repo" {
  count                  = var.account_level ? 1 : 0
  source                 = "../../../../modules/shared/team-repo"
  name                   = var.repo
  create                 = var.owns_repo
  team_slug              = var.team_slug
  environment            = var.environment
  prod_reviewer_team_ids = var.prod_reviewer_team_ids
  template_values        = var.template_values
  variables = merge(var.extra_repo_variables, {
    AWS_DEPLOY_ROLE_ARN      = module.baseline[0].deploy_role_arn
    AWS_PLAN_ROLE_ARN        = module.baseline[0].plan_role_arn
    AWS_REGION               = local.aws_region
    STATE_BUCKET             = module.baseline[0].state_bucket
    FIRST_ENVIRONMENT        = var.first_environment
    ENVIRONMENTS_JSON        = jsonencode(var.environments)
    TAGS_JSON                = jsonencode(merge(var.tags, { backup = var.backup_tier, repo = var.repo }))
    PERMISSIONS_BOUNDARY_ARN = aws_iam_policy.boundary[0].arn
    }, length(module.vpc) > 0 ? {
    VPC_ID          = module.vpc[0].vpc_id
    SUBNET_IDS_JSON = jsonencode(module.vpc[0].subnet_ids)
    EXECUTE_API_ID  = data.terraform_remote_state.network[0].outputs.hub.execute_api_id
  } : {})
}

data "aws_caller_identity" "this" {}

data "terraform_remote_state" "bootstrap" {
  backend = "s3"
  config = {
    bucket       = var.state_bucket
    key          = "platform/aws/00-bootstrap.tfstate"
    region       = var.home_region
    use_lockfile = true
  }
}
