# Clean recovery (docs/runbooks/clean-recovery.md, decision 0078): restores land in sec-recovery, copied from the central vault only.
locals {
  recovery_region = "ap-southeast-4"
}

resource "aws_kms_key" "recovery" {
  provider                = aws.recovery
  region                  = local.recovery_region
  description             = "Clean recovery vault"
  enable_key_rotation     = true
  deletion_window_in_days = 30
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "Root"
        Effect    = "Allow"
        Principal = { AWS = "arn:aws:iam::${local.account_ids["sec-recovery"]}:root" }
        Action    = "kms:*"
        Resource  = "*"
      },
      {
        Sid       = "CentralVaultCopies"
        Effect    = "Allow"
        Principal = { AWS = "arn:aws:iam::${local.vault_account}:root" }
        Action    = ["kms:Decrypt", "kms:GenerateDataKey*", "kms:DescribeKey", "kms:CreateGrant"]
        Resource  = "*"
      }
    ]
  })
}

resource "aws_backup_vault" "recovery" {
  provider      = aws.recovery
  region        = local.recovery_region
  name          = "lz-recovery"
  kms_key_arn   = aws_kms_key.recovery.arn
  force_destroy = false
}

resource "aws_backup_vault_policy" "recovery" {
  provider          = aws.recovery
  region            = local.recovery_region
  backup_vault_name = aws_backup_vault.recovery.name
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid       = "CopiesFromCentralVaultOnly"
      Effect    = "Allow"
      Principal = { AWS = "arn:aws:iam::${local.vault_account}:root" }
      Action    = "backup:CopyIntoBackupVault"
      Resource  = "*"
    }]
  })
}

# AWS Backup restores only in the account that holds the copy, so it needs its own restore role here.
resource "aws_iam_role" "recovery_restore" {
  provider    = aws.recovery
  name        = "lz-recovery-restore"
  path        = "/service-role/"
  description = "AWS Backup only: restores copies from the central vault into sec-recovery"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "backup.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy_attachment" "recovery_restore" {
  provider   = aws.recovery
  role       = aws_iam_role.recovery_restore.name
  policy_arn = "arn:${data.aws_partition.current.partition}:iam::aws:policy/service-role/AWSBackupServiceRolePolicyForRestores"
}
