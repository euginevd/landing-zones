# Control Tower landing zone 4.0 with its CloudTrail, Config and AWS Backup integrations on.
# 4.0 lets the group define its own OUs; layer 10 creates and registers them.

data "aws_partition" "current" {}

resource "aws_kms_key" "control_tower" {
  description             = "Control Tower: CloudTrail, Config and log buckets"
  enable_key_rotation     = true
  deletion_window_in_days = 30
  multi_region            = true
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "Root"
        Effect    = "Allow"
        Principal = { AWS = "arn:${data.aws_partition.current.partition}:iam::${aws_organizations_organization.this.master_account_id}:root" }
        Action    = "kms:*"
        Resource  = "*"
      },
      {
        Sid       = "ConfigAndCloudTrail"
        Effect    = "Allow"
        Principal = { Service = ["config.amazonaws.com", "cloudtrail.amazonaws.com"] }
        Action    = ["kms:GenerateDataKey*", "kms:Decrypt", "kms:DescribeKey"]
        Resource  = "*"
        Condition = { StringEquals = { "aws:SourceOrgID" = aws_organizations_organization.this.id } }
      }
    ]
  })
}

resource "aws_kms_key" "backup" {
  description             = "Control Tower AWS Backup integration, replicated to every governed region"
  enable_key_rotation     = true
  deletion_window_in_days = 30
  multi_region            = true
}

# Service roles Control Tower needs when the landing zone is created through the API.
locals {
  ct_roles = {
    AWSControlTowerAdmin = {
      service  = "controltower.amazonaws.com"
      policies = ["arn:${data.aws_partition.current.partition}:iam::aws:policy/service-role/AWSControlTowerServiceRolePolicy"]
    }
    AWSControlTowerCloudTrailRole = {
      service  = "cloudtrail.amazonaws.com"
      policies = []
    }
    AWSControlTowerStackSetRole = {
      service  = "cloudformation.amazonaws.com"
      policies = []
    }
    AWSControlTowerConfigAggregatorRoleForOrganizations = {
      service  = "config.amazonaws.com"
      policies = ["arn:${data.aws_partition.current.partition}:iam::aws:policy/service-role/AWSConfigRoleForOrganizations"]
    }
  }
}

resource "aws_iam_role" "control_tower" {
  for_each = local.ct_roles
  name     = each.key
  path     = "/service-role/"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = each.value.service }
      Action    = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy_attachment" "control_tower" {
  for_each   = { for p in flatten([for r, v in local.ct_roles : [for a in v.policies : { role = r, arn = a }]]) : "${p.role}|${p.arn}" => p }
  role       = aws_iam_role.control_tower[each.value.role].name
  policy_arn = each.value.arn
}

resource "aws_iam_role_policy" "ct_cloudtrail" {
  name = "cloudtrail-to-logs"
  role = aws_iam_role.control_tower["AWSControlTowerCloudTrailRole"].id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = ["logs:CreateLogStream", "logs:PutLogEvents"]
      Resource = "arn:${data.aws_partition.current.partition}:logs:*:*:log-group:aws-controltower/CloudTrailLogs:*"
    }]
  })
}

resource "aws_iam_role_policy" "ct_stackset" {
  name = "assume-execution-role"
  role = aws_iam_role.control_tower["AWSControlTowerStackSetRole"].id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = "sts:AssumeRole"
      Resource = "arn:${data.aws_partition.current.partition}:iam::*:role/AWSControlTowerExecution"
    }]
  })
}

locals {
  manifest = {
    governedRegions = var.governed_regions
    organizationStructure = {
      security = { name = aws_organizations_organizational_unit.security.name }
    }
    centralizedLogging = {
      accountId = aws_organizations_account.core["sec-log-archive"].id
      enabled   = true
      configurations = {
        loggingBucket       = { retentionDays = var.log_retention_days }
        accessLoggingBucket = { retentionDays = var.log_retention_days }
        kmsKeyArn           = aws_kms_key.control_tower.arn
      }
    }
    securityRoles = {
      accountId = aws_organizations_account.core["sec-security-tooling"].id
      enabled   = true
    }
    config = {
      accountId = aws_organizations_account.core["sec-log-archive"].id
      enabled   = true
      configurations = {
        loggingBucket       = { retentionDays = var.log_retention_days }
        accessLoggingBucket = { retentionDays = var.log_retention_days }
        kmsKeyArn           = aws_kms_key.control_tower.arn
      }
    }
    backup = {
      enabled = true
      configurations = {
        centralBackup = { accountId = aws_organizations_account.core["sec-backup-vault"].id }
        backupAdmin   = { accountId = aws_organizations_account.core["sec-backup-admin"].id }
        kmsKeyArn     = aws_kms_key.backup.arn
      }
    }
    # Identity Center is delegated to infra-identity and managed in layer 20, not by Control Tower.
    accessManagement = { enabled = false }
  }
}

resource "aws_controltower_landing_zone" "this" {
  version       = "4.0"
  manifest_json = jsonencode(local.manifest)
  depends_on = [
    aws_iam_role.control_tower,
    aws_iam_role_policy_attachment.control_tower,
  ]
}
