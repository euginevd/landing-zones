# Backup (docs/spec/aws.md section 8, docs/standards/backup.md): central vaults with Vault Lock
# in sec-backup-vault, a multi-Region key in all three regions, org backup policies by tag that
# copy to the central vault and from Sydney to Melbourne, and Backup Audit Manager (GR-14).

locals {
  central_vault = "lz-central"
  tiers = {
    "tier-critical"  = { schedule = "cron(0 * * * ? *)", local_days = 35, central_days = 2557, copy_cron = "cron(0 14 * * ? *)" }
    "tier-important" = { schedule = "cron(0 14 * * ? *)", local_days = 35, central_days = 365, copy_cron = "cron(0 14 * * ? *)" }
    "tier-standard"  = { schedule = "cron(0 14 * * ? *)", local_days = 14, central_days = 90, copy_cron = "cron(0 14 ? * SUN *)" }
  }
  vault_account = local.account_ids["sec-backup-vault"]
}

resource "aws_kms_key" "backup" {
  provider                = aws.backup_vault
  description             = "Central backup vaults, multi-Region"
  multi_region            = true
  enable_key_rotation     = true
  deletion_window_in_days = 30
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "Root"
        Effect    = "Allow"
        Principal = { AWS = "arn:aws:iam::${local.vault_account}:root" }
        Action    = "kms:*"
        Resource  = "*"
      },
      {
        Sid       = "OrgBackupCopies"
        Effect    = "Allow"
        Principal = { AWS = "*" }
        Action    = ["kms:Decrypt", "kms:GenerateDataKey*", "kms:DescribeKey", "kms:CreateGrant"]
        Resource  = "*"
        Condition = { StringEquals = { "aws:PrincipalOrgID" = local.org_id } }
      }
    ]
  })
}

resource "aws_kms_replica_key" "backup" {
  provider        = aws.backup_vault
  for_each        = toset([for r in var.regions : r if r != var.home_region])
  region          = each.value
  primary_key_arn = aws_kms_key.backup.arn
  description     = "Central backup vaults, replica"
}

locals {
  backup_key_arn = merge(
    { (var.home_region) = aws_kms_key.backup.arn },
    { for r, k in aws_kms_replica_key.backup : r => k.arn },
  )
}

resource "aws_backup_vault" "central" {
  provider      = aws.backup_vault
  for_each      = local.regions
  region        = each.value
  name          = local.central_vault
  kms_key_arn   = local.backup_key_arn[each.value]
  force_destroy = false
}

# Compliance-mode Vault Lock: after the 3-day grace period nobody, root included, can delete
# backups early or shorten retention.
resource "aws_backup_vault_lock_configuration" "central" {
  provider            = aws.backup_vault
  for_each            = local.regions
  region              = each.value
  backup_vault_name   = aws_backup_vault.central[each.value].name
  min_retention_days  = 7
  max_retention_days  = 2557
  changeable_for_days = 3
}

resource "aws_backup_vault_policy" "central" {
  provider          = aws.backup_vault
  for_each          = local.regions
  region            = each.value
  backup_vault_name = aws_backup_vault.central[each.value].name
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "AllowCopiesFromOrg"
        Effect    = "Allow"
        Principal = { AWS = "*" }
        Action    = "backup:CopyIntoBackupVault"
        Resource  = "*"
        Condition = { StringEquals = { "aws:PrincipalOrgID" = local.org_id } }
      },
      {
        Sid       = "DenyDeletes"
        Effect    = "Deny"
        Principal = { AWS = "*" }
        Action    = ["backup:DeleteRecoveryPoint", "backup:UpdateRecoveryPointLifecycle", "backup:DeleteBackupVault"]
        Resource  = "*"
      }
    ]
  })
}

# Org backup policy: resources opt in by the `backup` tag; each plan backs up to the account's
# local vault, copies to the central vault, copies Sydney backups to Melbourne, and tier-critical to the air-gapped vault.
locals {
  backup_policy = {
    plans = {
      for tier, t in local.tiers : "lz-${tier}" => {
        regions = { "@@assign" = var.regions }
        rules = {
          "${tier}-rule" = {
            schedule_expression         = { "@@assign" = t.schedule }
            start_backup_window_minutes = { "@@assign" = "60" }
            target_backup_vault_name    = { "@@assign" = "lz-local" }
            lifecycle                   = { delete_after_days = { "@@assign" = tostring(t.local_days) } }
            copy_actions = merge(
              {
                "arn:aws:backup:$region:${local.vault_account}:backup-vault:${local.central_vault}" = {
                  target_backup_vault_arn = { "@@assign" = "arn:aws:backup:$region:${local.vault_account}:backup-vault:${local.central_vault}" }
                  lifecycle               = { delete_after_days = { "@@assign" = tostring(t.central_days) } }
                }
              },
              {
                "arn:aws:backup:ap-southeast-4:${local.vault_account}:backup-vault:${local.central_vault}" = {
                  target_backup_vault_arn = { "@@assign" = "arn:aws:backup:ap-southeast-4:${local.vault_account}:backup-vault:${local.central_vault}" }
                  lifecycle               = { delete_after_days = { "@@assign" = tostring(t.central_days) } }
                }
              },
              tier != "tier-critical" ? {} : {
                "arn:aws:backup:ap-southeast-4:${local.vault_account}:backup-vault:lz-airgap" = {
                  target_backup_vault_arn = { "@@assign" = "arn:aws:backup:ap-southeast-4:${local.vault_account}:backup-vault:lz-airgap" }
                  lifecycle               = { delete_after_days = { "@@assign" = tostring(t.central_days) } }
                }
              }
            )
          }
        }
        selections = {
          tags = {
            "${tier}-by-tag" = {
              iam_role_arn = { "@@assign" = "arn:aws:iam::$account:role/service-role/AWSBackupDefaultServiceRole" }
              tag_key      = { "@@assign" = "backup" }
              tag_value    = { "@@assign" = [tier] }
            }
          }
        }
      }
    }
  }
}

resource "aws_organizations_policy" "backup" {
  name        = "lz-backup-tiers"
  description = "Backup plans by tier, by tag, copying to the central vault and to Melbourne"
  type        = "BACKUP_POLICY"
  content     = jsonencode(local.backup_policy)
}

resource "aws_organizations_policy_attachment" "backup" {
  for_each  = { workloads = local.ou_ids["workloads"], infrastructure = local.ou_ids["infrastructure"] }
  policy_id = aws_organizations_policy.backup.id
  target_id = each.value
}

# GR-14 (detective): Backup Audit Manager framework, reported from sec-backup-admin.
resource "aws_backup_framework" "gr14" {
  provider    = aws.backup_admin
  name        = "lz_gr14_backups_by_tier"
  description = "GR-14 backups on by tier"
  control {
    name = "BACKUP_RESOURCES_PROTECTED_BY_BACKUP_PLAN"
    scope {
      tags = { "criticality" = "critical" }
    }
  }
  control {
    name = "BACKUP_RECOVERY_POINT_MINIMUM_RETENTION_CHECK"
    input_parameter {
      name  = "requiredRetentionDays"
      value = "14"
    }
  }
  control {
    name = "BACKUP_RECOVERY_POINT_ENCRYPTED"
  }
  control {
    name = "BACKUP_RESOURCES_PROTECTED_BY_BACKUP_VAULT_LOCK"
    scope {
      tags = { "criticality" = "critical" }
    }
  }
  control {
    name = "BACKUP_RESOURCES_PROTECTED_BY_CROSS_REGION"
    input_parameter {
      name  = "crossRegionList"
      value = "ap-southeast-4"
    }
    scope {
      tags = { "criticality" = "critical" }
    }
  }
}
