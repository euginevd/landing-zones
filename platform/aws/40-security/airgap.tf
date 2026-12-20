# Air-gapped Melbourne vault for tier-critical copies; restoring or detaching it needs the approval team.
locals {
  airgap_vault  = "lz-airgap"
  airgap_region = "ap-southeast-4"
}

resource "aws_cloudcontrolapi_resource" "airgap" {
  provider  = aws.backup_vault
  region    = local.airgap_region
  type_name = "AWS::Backup::LogicallyAirGappedBackupVault"
  desired_state = jsonencode(merge(
    {
      BackupVaultName  = local.airgap_vault
      MinRetentionDays = 7
      MaxRetentionDays = 2557
      EncryptionKeyArn = local.backup_key_arn[local.airgap_region]
      AccessPolicy = {
        Version = "2012-10-17"
        Statement = [{
          Sid       = "AllowCopiesFromOrg"
          Effect    = "Allow"
          Principal = { AWS = "*" }
          Action    = "backup:CopyIntoBackupVault"
          Resource  = "*"
          Condition = { StringEquals = { "aws:PrincipalOrgID" = local.org_id } }
        }]
      }
    },
    var.mpa_approval_team_arn == null ? {} : { MpaApprovalTeamArn = var.mpa_approval_team_arn },
  ))

  lifecycle {
    prevent_destroy = true
  }
}

check "airgap_has_approval_team" {
  assert {
    condition     = var.mpa_approval_team_arn != null
    error_message = "The air-gapped vault has no multi-party approval team yet. Create it in the recovery organisation (docs/standards/backup.md) and set mpa_approval_team_arn."
  }
}
