# Clean recovery (docs/runbooks/clean-recovery.md): restores land in sec-recovery, copied from the central vault only.
resource "aws_kms_key" "recovery" {
  provider                = aws.recovery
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
  name          = "lz-recovery"
  kms_key_arn   = aws_kms_key.recovery.arn
  force_destroy = false
}

resource "aws_backup_vault_policy" "recovery" {
  provider          = aws.recovery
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
