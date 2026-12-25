# Web app blueprint, workload part: the shared base plus an image registry and an ECS cluster, under the account's key.
# Optional parts: AI (ai.tf) and a PostgreSQL database (database.tf).

locals {
  web        = var.account_level
  repo_extra = local.web ? { ECR_REPOSITORY = var.repo, ECS_CLUSTER = "${var.account_name}-${var.region}" } : {}
}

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
  boundary_actions       = ["ecs:*", "ecr:*", "elasticloadbalancing:*", "application-autoscaling:*", "servicediscovery:*", "lambda:*", "apigateway:*", "execute-api:*", "dynamodb:*", "s3:*", "sqs:*", "sns:*", "events:*", "states:*", "acm:DescribeCertificate", "acm:ListCertificates"]
  boundary_statements    = local.ai_boundary
  extra_repo_variables   = merge(local.repo_extra, local.database_variables)
}

resource "aws_ecr_repository" "app" {
  count                = local.web ? 1 : 0
  name                 = var.repo
  image_tag_mutability = "IMMUTABLE"
  image_scanning_configuration {
    scan_on_push = true
  }
  encryption_configuration {
    encryption_type = "KMS"
    kms_key         = module.base.kms_key_arn
  }
  tags = var.tags
}

resource "aws_ecr_lifecycle_policy" "app" {
  count      = local.web ? 1 : 0
  repository = aws_ecr_repository.app[0].name
  policy = jsonencode({
    rules = [{
      rulePriority = 1
      description  = "Keep the last 50 images"
      selection    = { tagStatus = "any", countType = "imageCountMoreThan", countNumber = 50 }
      action       = { type = "expire" }
    }]
  })
}

# One cluster per region; the team repo adds services, task definitions and an internal load balancer.
resource "aws_ecs_cluster" "this" {
  name = "${var.account_name}-${var.region}"
  setting {
    name  = "containerInsights"
    value = "enhanced"
  }
  tags = var.tags
}
