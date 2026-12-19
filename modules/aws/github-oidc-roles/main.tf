# A read-only plan role and a deploy role, both trusted only by one GitHub repo through OIDC.
# No access keys exist for either (GR-09).
locals {
  issuer       = "token.actions.githubusercontent.com"
  provider_arn = var.create_oidc_provider ? aws_iam_openid_connect_provider.github[0].arn : var.oidc_provider_arn
  repo         = var.github_repository
  deploy_subjects = coalesce(var.deploy_subjects, [
    "repo:${local.repo}:ref:refs/heads/main",
    "repo:${local.repo}:environment:prod",
    "repo:${local.repo}:environment:dev",
  ])

  plan_trust = {
    Version = "2012-10-17"
    Statement = [{
      Sid       = "GitHubOidcPlan"
      Effect    = "Allow"
      Principal = { Federated = local.provider_arn }
      Action    = "sts:AssumeRoleWithWebIdentity"
      Condition = {
        StringEquals = { "${local.issuer}:aud" = "sts.amazonaws.com" }
        StringLike   = { "${local.issuer}:sub" = "repo:${local.repo}:*" }
      }
    }]
  }
  deploy_trust = {
    Version = "2012-10-17"
    Statement = [{
      Sid       = "GitHubOidcDeploy"
      Effect    = "Allow"
      Principal = { Federated = local.provider_arn }
      Action    = "sts:AssumeRoleWithWebIdentity"
      Condition = {
        StringEquals = {
          "${local.issuer}:aud" = "sts.amazonaws.com"
          "${local.issuer}:sub" = local.deploy_subjects
        }
      }
    }]
  }
}

resource "aws_iam_openid_connect_provider" "github" {
  count          = var.create_oidc_provider ? 1 : 0
  url            = "https://${local.issuer}"
  client_id_list = ["sts.amazonaws.com"]
}

resource "aws_iam_role" "plan" {
  name                 = "${var.name_prefix}-plan"
  description          = "Read-only plan role for ${local.repo}, trusted through GitHub OIDC"
  assume_role_policy   = jsonencode(local.plan_trust)
  max_session_duration = var.max_session_duration
}

resource "aws_iam_role" "deploy" {
  name                 = "${var.name_prefix}-deploy"
  description          = "Deploy role for ${local.repo}: the only identity that writes (GR-05)"
  assume_role_policy   = jsonencode(local.deploy_trust)
  max_session_duration = var.max_session_duration
  tags                 = var.deploy_role_tags
}

resource "aws_iam_role_policy_attachment" "plan" {
  for_each   = toset(var.plan_policy_arns)
  role       = aws_iam_role.plan.name
  policy_arn = each.value
}

resource "aws_iam_role_policy_attachment" "deploy" {
  for_each   = toset(var.deploy_policy_arns)
  role       = aws_iam_role.deploy.name
  policy_arn = each.value
}

resource "aws_iam_role_policy" "plan_state" {
  count = var.state_bucket_arn == null ? 0 : 1
  name  = "terraform-state-read-and-lock"
  role  = aws_iam_role.plan.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid      = "ReadState"
        Effect   = "Allow"
        Action   = ["s3:ListBucket", "s3:GetObject"]
        Resource = [var.state_bucket_arn, "${var.state_bucket_arn}/*"]
      },
      {
        Sid      = "LockState"
        Effect   = "Allow"
        Action   = ["s3:PutObject", "s3:DeleteObject"]
        Resource = ["${var.state_bucket_arn}/*.tflock"]
      }
    ]
  })
}
