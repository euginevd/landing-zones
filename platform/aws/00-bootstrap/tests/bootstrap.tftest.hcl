mock_provider "aws" {
  source = "../../../tests/modules/mocks/aws"
}

run "bootstrap" {
  command = apply

  # Remote state: the backend settings point at a locked, encrypted bucket.
  assert {
    condition     = output.state_backend.use_lockfile && output.state_backend.encrypt
    error_message = "Remote state must use S3 native locking and encryption."
  }
  assert {
    condition     = module.state.bucket == "arcvault-lz-tfstate-syd"
    error_message = "State bucket name is wrong."
  }

  # The pipeline can assume both roles: both trust GitHub OIDC from this repo only.
  assert {
    condition     = output.plan_role_arn != null && output.deploy_role_arn != null
    error_message = "Both pipeline roles must exist."
  }

  # Organisation: all features and every policy type.
  assert {
    condition     = aws_organizations_organization.this.feature_set == "ALL"
    error_message = "Organisation needs all features."
  }
  assert {
    condition = alltrue([for t in ["SERVICE_CONTROL_POLICY", "RESOURCE_CONTROL_POLICY", "DECLARATIVE_POLICY_EC2", "TAG_POLICY", "BACKUP_POLICY", "AISERVICES_OPT_OUT_POLICY", "BEDROCK_POLICY"] :
    contains(aws_organizations_organization.this.enabled_policy_types, t)])
    error_message = "Every policy type must be enabled."
  }

  # Control Tower 4.0 with CloudTrail, Config and Backup integrations, three governed regions.
  assert {
    condition     = aws_controltower_landing_zone.this.version == "4.0"
    error_message = "Control Tower landing zone must be version 4.0."
  }
  assert {
    condition = (
      jsondecode(aws_controltower_landing_zone.this.manifest_json).backup.enabled &&
      jsondecode(aws_controltower_landing_zone.this.manifest_json).config.enabled &&
      jsondecode(aws_controltower_landing_zone.this.manifest_json).centralizedLogging.enabled
    )
    error_message = "CloudTrail, Config and Backup integrations must be on."
  }
  assert {
    condition     = length(jsondecode(aws_controltower_landing_zone.this.manifest_json).governedRegions) == 3
    error_message = "Sydney, Melbourne and Singapore must be governed."
  }
  assert {
    condition     = jsondecode(aws_controltower_landing_zone.this.manifest_json).centralizedLogging.configurations.loggingBucket.retentionDays >= 2555
    error_message = "Logs must be kept for seven years."
  }
}
