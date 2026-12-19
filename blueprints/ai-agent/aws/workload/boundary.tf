# App roles (decision aws/0021): the team repo makes its own roles, named <account>-*, always inside this boundary.
# The deploy role can't make any other kind, and lz-scp-pipeline-only refuses an unbounded role account-wide (GR-05).

locals {
  boundary_name = "${var.account_name}-boundary"
  boundary_arn  = "arn:aws:iam::${local.account_id}:policy/${local.boundary_name}"
  app_roles     = "arn:aws:iam::${local.account_id}:role/${var.account_name}-*"
  # Roles named like app roles that are the platform's, so the team can't touch them.
  # Broad AWS managed policies no app role needs; the boundary would cap them, but they shouldn't be asked for.
  admin_policies = [for p in ["AdministratorAccess", "PowerUserAccess", "IAMFullAccess", "AdministratorAccess-*", "job-function/*"] : "arn:aws:iam::aws:policy/${p}"]
  platform_roles = [for r in ["deploy", "plan", "agent-gateway"] : "arn:aws:iam::${local.account_id}:role/${var.account_name}-${r}"]
}

resource "aws_iam_policy" "boundary" {
  count       = var.account_level ? 1 : 0
  name        = local.boundary_name
  description = "Most any ${var.account_name} app role may do: agent workload services in this account and approved models, no IAM"
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "AgentWorkloadServicesInThisAccount"
        Effect = "Allow"
        Action = [
          "bedrock:*", "bedrock-agentcore:*", "s3:*", "s3vectors:*", "dynamodb:*", "states:*", "lambda:*", "events:*",
          "logs:*", "xray:*", "cloudwatch:*", "ecr:*", "appconfig:*", "firehose:*", "sqs:*", "sns:*", "execute-api:*",
          "ssm:GetParameter*", "secretsmanager:GetSecretValue", "kms:Decrypt", "kms:Encrypt", "kms:GenerateDataKey*",
          "kms:ReEncrypt*", "kms:DescribeKey", "ec2:CreateNetworkInterface", "ec2:DeleteNetworkInterface",
          "ec2:DescribeNetworkInterfaces", "ec2:DescribeSubnets", "ec2:DescribeSecurityGroups", "ec2:DescribeVpcs",
          "ec2:AssignPrivateIpAddresses", "ec2:UnassignPrivateIpAddresses",
        ]
        Resource  = "*"
        Condition = { StringEqualsIfExists = { "aws:ResourceAccount" = local.account_id } }
      },
      {
        Sid      = "ApprovedModels"
        Effect   = "Allow"
        Action   = ["bedrock:InvokeModel", "bedrock:InvokeModelWithResponseStream", "bedrock:Converse", "bedrock:ConverseStream"]
        Resource = ["arn:aws:bedrock:*::foundation-model/*", "arn:aws:bedrock:*:*:inference-profile/au.*"]
      },
      {
        Sid      = "PassOwnAppRoles"
        Effect   = "Allow"
        Action   = "iam:PassRole"
        Resource = local.app_roles
      },
      {
        Sid      = "NeverPlatformRoles"
        Effect   = "Deny"
        Action   = ["iam:PassRole", "sts:AssumeRole"]
        Resource = local.platform_roles
      },
    ]
  })
}

# The deploy role has PowerUserAccess, which leaves out IAM. This adds back only what an app needs for its own roles.
resource "aws_iam_role_policy" "deploy_app_roles" {
  count = var.account_level ? 1 : 0
  name  = "app-roles-inside-boundary"
  role  = "${var.account_name}-deploy"
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "CreateAppRolesWithBoundary"
        Effect    = "Allow"
        Action    = ["iam:CreateRole", "iam:PutRolePolicy", "iam:DeleteRolePolicy", "iam:AttachRolePolicy", "iam:DetachRolePolicy", "iam:PutRolePermissionsBoundary"]
        Resource  = local.app_roles
        Condition = { StringEquals = { "iam:PermissionsBoundary" = aws_iam_policy.boundary[0].arn } }
      },
      {
        Sid    = "ManageAppRoles"
        Effect = "Allow"
        Action = [
          "iam:DeleteRole", "iam:UpdateRole", "iam:UpdateRoleDescription", "iam:UpdateAssumeRolePolicy", "iam:TagRole",
          "iam:UntagRole", "iam:PassRole", "iam:GetRole", "iam:GetRolePolicy", "iam:ListRolePolicies",
          "iam:ListAttachedRolePolicies", "iam:ListInstanceProfilesForRole", "iam:ListRoleTags",
        ]
        Resource = local.app_roles
      },
      {
        Sid      = "ReadBoundary"
        Effect   = "Allow"
        Action   = ["iam:GetPolicy", "iam:GetPolicyVersion", "iam:ListPolicyVersions"]
        Resource = aws_iam_policy.boundary[0].arn
      },
      {
        Sid       = "LeavePlatformIdentitiesAlone"
        Effect    = "Deny"
        NotAction = ["iam:Get*", "iam:List*"]
        Resource  = concat(local.platform_roles, [local.boundary_arn])
      },
      {
        Sid       = "NoAdminPolicies"
        Effect    = "Deny"
        Action    = ["iam:AttachRolePolicy", "iam:PutRolePermissionsBoundary"]
        Resource  = "*"
        Condition = { ArnLike = { "iam:PolicyARN" = local.admin_policies } }
      },
      {
        Sid      = "NeverDropTheBoundary"
        Effect   = "Deny"
        Action   = "iam:DeleteRolePermissionsBoundary"
        Resource = "*"
      },
    ]
  })
  depends_on = [module.baseline]
}
