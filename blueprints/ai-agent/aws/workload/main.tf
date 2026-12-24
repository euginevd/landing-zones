# AI agent blueprint, workload part: the shared base plus the agent runtime pieces (ai.tf).

module "base" {
  source                 = "../../../base/aws/workload"
  account_name           = var.account_name
  repo                   = var.repo
  github_owner           = var.github_owner
  environment            = var.environment
  region                 = var.region
  regions                = var.regions
  account_level          = var.account_level
  owns_repo              = var.owns_repo
  first_environment      = var.first_environment
  environments           = var.environments
  tags                   = var.tags
  backup_tier            = var.backup_tier
  team_slug              = var.team_slug
  prod_reviewer_team_ids = var.prod_reviewer_team_ids
  template_values        = var.template_values
  state_bucket           = var.state_bucket
  home_region            = var.home_region
  network                = var.network
  decommission           = var.decommission
  hold_days              = var.hold_days
  platform_role_names    = ["agent-gateway"]
  boundary_actions = concat([
    "bedrock:*",
    "bedrock-agentcore:*",
    "s3:*",
    "s3vectors:*",
    "dynamodb:*",
    "dsql:*",
    "textract:*",
    "states:*",
    "lambda:*",
    "events:*",
    "logs:*",
    "xray:*",
    "cloudwatch:*",
    "ecr:*",
    "appconfig:*",
    "firehose:*",
    "sqs:*",
    "sns:*",
    "execute-api:*",
    "ssm:GetParameter*",
    "secretsmanager:GetSecretValue",
    "kms:Decrypt",
    "kms:Encrypt",
    "kms:GenerateDataKey*",
    "kms:ReEncrypt*",
    "kms:DescribeKey",
    "ec2:CreateNetworkInterface",
    "ec2:DeleteNetworkInterface",
    "ec2:DescribeNetworkInterfaces",
    "ec2:DescribeSubnets",
    "ec2:DescribeSecurityGroups",
    "ec2:DescribeVpcs",
    "ec2:AssignPrivateIpAddresses",
    "ec2:UnassignPrivateIpAddresses",
    # Test sign-in only: no app role sets a password in prod.
  ], contains(["dev", "test"], var.environment) ? ["cognito-idp:AdminSetUserPassword"] : [])
  boundary_statements = [{
    Sid      = "ApprovedModels"
    Effect   = "Allow"
    Action   = ["bedrock:InvokeModel", "bedrock:InvokeModelWithResponseStream", "bedrock:Converse", "bedrock:ConverseStream"]
    Resource = ["arn:aws:bedrock:*::foundation-model/*", "arn:aws:bedrock:*:*:inference-profile/au.*"]
  }]
}

locals {
  account_id   = module.base.account_id
  aws_region   = module.base.aws_region
  kms_key_arn  = module.base.kms_key_arn
  log_bucket   = module.base.log_bucket
  region_codes = { sydney = "syd", melbourne = "mel", singapore = "sgp" }
  logs_copied  = var.region == "singapore" # No log archive there: logs are copied to Sydney (decision 0084).
}

moved {
  from = module.baseline
  to   = module.base.module.baseline
}

moved {
  from = aws_iam_role.backup
  to   = module.base.aws_iam_role.backup
}

moved {
  from = aws_iam_role_policy_attachment.backup
  to   = module.base.aws_iam_role_policy_attachment.backup
}

moved {
  from = aws_backup_vault.local
  to   = module.base.aws_backup_vault.local
}

moved {
  from = module.repo
  to   = module.base.module.repo
}

moved {
  from = module.vpc
  to   = module.base.module.vpc
}

moved {
  from = aws_resiliencehub_resiliency_policy.this
  to   = module.base.aws_resiliencehub_resiliency_policy.this
}

moved {
  from = aws_resiliencehubv2_policy.this
  to   = module.base.aws_resiliencehubv2_policy.this
}

moved {
  from = aws_iam_role.resiliencehub
  to   = module.base.aws_iam_role.resiliencehub
}

moved {
  from = aws_iam_role_policy_attachment.resiliencehub
  to   = module.base.aws_iam_role_policy_attachment.resiliencehub
}

moved {
  from = aws_resiliencehubv2_service.this
  to   = module.base.aws_resiliencehubv2_service.this
}

moved {
  from = aws_resiliencehubv2_input_source.tagged
  to   = module.base.aws_resiliencehubv2_input_source.tagged
}

moved {
  from = aws_iam_policy.boundary
  to   = module.base.aws_iam_policy.boundary
}

moved {
  from = aws_iam_role_policy.deploy_app_roles
  to   = module.base.aws_iam_role_policy.deploy_app_roles
}
