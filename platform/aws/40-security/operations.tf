# Operations (docs/spec/aws.md section 12): Session Manager and patching org-wide, audit evidence, Private CA, quotas.

locals {
  ssm_targets = {
    TargetType                = "*"
    TargetOrganizationalUnits = join(",", [for k, v in local.ou_ids : v if !contains(["workloads", "suspended"], k)])
    TargetRegions             = join(",", var.regions)
  }
}

# Every EC2 instance gets the SSM role by default, so Session Manager works with no SSH, key pairs or bastions.
resource "aws_ssmquicksetup_configuration_manager" "host_management" {
  name        = "lz-host-management"
  description = "Default Host Management, agent updates and inventory, org-wide"
  configuration_definition {
    type = "AWSQuickSetupType-DHMC"
    parameters = merge(local.ssm_targets, {
      UpdateSSMAgent = "true"
    })
  }
  configuration_definition {
    type = "AWSQuickSetupType-SSMHostMgmt"
    parameters = merge(local.ssm_targets, {
      UpdateSSMAgent       = "true"
      CollectInventory     = "true"
      ScanInstances        = "true"
      UpdateEc2LaunchAgent = "true"
    })
  }
}

# ASD Essentials PRO-06: scan daily, install weekly; critical patches are pushed out of cycle within 48 hours.
resource "aws_ssmquicksetup_configuration_manager" "patching" {
  name        = "lz-patch-policy"
  description = "Patch policy: daily scan, weekly install"
  configuration_definition {
    type = "AWSQuickSetupType-PatchPolicy"
    parameters = merge(local.ssm_targets, {
      ConfigurationOptionsPatchOperation = "ScanAndInstall"
      ConfigurationOptionsScanValue      = "cron(0 13 * * ? *)"
      ConfigurationOptionsInstallValue   = "cron(0 15 ? * SAT *)"
      PatchBaselineUseDefault            = "default"
      RebootOption                       = "RebootIfNeeded"
      RateControlConcurrency             = "10%"
      RateControlErrorThreshold          = "2%"
      IsPolicyAttachAllowed              = "true"
      OutputLogEnableS3                  = "false"
    })
  }
}

# ---- Audit evidence: AWS Assurance when the provider supports it. Audit Manager is closed to new accounts, so it is
# off unless the group already uses it (decision aws/0018) ----

resource "aws_auditmanager_organization_admin_account_registration" "this" {
  count            = var.audit_manager ? 1 : 0
  admin_account_id = local.account_ids["sec-security-tooling"]
}

locals {
  evidence_controls = {
    "cps234-36-mfa-privileged"  = { framework = "APRA CPS 234", text = "Privileged access needs MFA", type = "AWS_Security_Hub", keyword = "IAM.6" }
    "cps234-36-logging"         = { framework = "APRA CPS 234", text = "Security events are logged centrally", type = "AWS_Config", keyword = "CLOUD_TRAIL_ENABLED" }
    "cps234-36-encryption"      = { framework = "APRA CPS 234", text = "Data at rest is encrypted", type = "AWS_Config", keyword = "S3_BUCKET_SERVER_SIDE_ENCRYPTION_ENABLED" }
    "asd-pro-06-patching"       = { framework = "ASD Essentials", text = "Operating systems are patched", type = "AWS_Config", keyword = "EC2_MANAGEDINSTANCE_PATCH_COMPLIANCE_STATUS_CHECK" }
    "asd-pro-12-restrict-admin" = { framework = "ASD Essentials", text = "Administrative privileges are restricted", type = "AWS_Security_Hub", keyword = "IAM.1" }
    "asd-pro-10-backups"        = { framework = "ASD Essentials", text = "Regular backups", type = "AWS_Config", keyword = "BACKUP_PLAN_MIN_FREQUENCY_AND_MIN_RETENTION_CHECK" }
  }
}

resource "aws_auditmanager_control" "this" {
  for_each    = var.audit_manager ? local.evidence_controls : {}
  provider    = aws.security
  name        = "lz-${each.key}"
  description = "${each.value.framework}: ${each.value.text}"
  control_mapping_sources {
    source_name          = each.value.keyword
    source_set_up_option = "System_Controls_Mapping"
    source_type          = each.value.type
    source_keyword = [{
      keyword_input_type = "SELECT_FROM_LIST"
      keyword_value      = each.value.keyword
    }]
  }
}

resource "aws_auditmanager_framework" "reef" {
  count           = var.audit_manager ? 1 : 0
  provider        = aws.security
  name            = "lz-apra-cps234-asd-essentials"
  description     = "Evidence for APRA CPS 234 and ASD Essentials"
  compliance_type = "APRA CPS 234"
  dynamic "control_sets" {
    for_each = toset([for c in local.evidence_controls : c.framework])
    content {
      name = control_sets.value
      dynamic "controls" {
        for_each = { for k, c in local.evidence_controls : k => c if c.framework == control_sets.value }
        content {
          id = aws_auditmanager_control.this[controls.key].id
        }
      }
    }
  }
}

resource "aws_s3_bucket" "evidence" {
  count               = var.audit_manager ? 1 : 0
  provider            = aws.security
  bucket              = "lz-audit-evidence-${local.account_ids["sec-security-tooling"]}"
  object_lock_enabled = true
}

resource "aws_s3_bucket_versioning" "evidence" {
  count    = var.audit_manager ? 1 : 0
  provider = aws.security
  bucket   = aws_s3_bucket.evidence[0].bucket
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_public_access_block" "evidence" {
  count                   = var.audit_manager ? 1 : 0
  provider                = aws.security
  bucket                  = aws_s3_bucket.evidence[0].bucket
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# Assumed by SecOps through the lz-security permission set to own the assessment.
resource "aws_iam_role" "audit_owner" {
  count    = var.audit_manager ? 1 : 0
  provider = aws.security
  name     = "lz-audit-evidence"
  assume_role_policy = jsonencode({
    Version   = "2012-10-17"
    Statement = [{ Effect = "Allow", Principal = { AWS = "arn:aws:iam::${local.account_ids["sec-security-tooling"]}:root" }, Action = "sts:AssumeRole", Condition = { ArnLike = { "aws:PrincipalArn" = "arn:aws:iam::*:role/aws-reserved/sso.amazonaws.com/*/AWSReservedSSO_lz-security_*" } } }]
  })
}

resource "aws_iam_role_policy_attachment" "audit_owner" {
  count      = var.audit_manager ? 1 : 0
  provider   = aws.security
  role       = aws_iam_role.audit_owner[0].name
  policy_arn = "arn:aws:iam::aws:policy/AWSAuditManagerAdministratorAccess"
}

resource "aws_auditmanager_assessment" "reef" {
  count        = var.audit_manager ? 1 : 0
  provider     = aws.security
  name         = "lz-org-assessment"
  description  = "Org-wide evidence, reported monthly to risk"
  framework_id = aws_auditmanager_framework.reef[0].id
  assessment_reports_destination {
    destination      = "s3://${aws_s3_bucket.evidence[0].bucket}/reports"
    destination_type = "S3"
  }
  roles {
    role_arn  = aws_iam_role.audit_owner[0].arn
    role_type = "PROCESS_OWNER"
  }
  scope {
    dynamic "aws_accounts" {
      for_each = toset(values(local.account_ids))
      content {
        id = aws_accounts.value
      }
    }
    dynamic "aws_services" {
      for_each = toset(["s3", "ec2", "iam", "cloudtrail", "kms", "backup"])
      content {
        service_name = aws_services.value
      }
    }
  }
  depends_on = [aws_auditmanager_organization_admin_account_registration.this]
}

resource "aws_auditmanager_assessment_report" "monthly" {
  count         = var.audit_manager ? 1 : 0
  provider      = aws.security
  name          = "lz-evidence-report"
  description   = "Evidence report for risk and internal audit"
  assessment_id = aws_auditmanager_assessment.reef[0].id
}

# ---- Private CA in infra-shared-services, shared with the org ----

resource "aws_acmpca_certificate_authority" "root" {
  provider                        = aws.shared_services
  type                            = "ROOT"
  usage_mode                      = "GENERAL_PURPOSE"
  permanent_deletion_time_in_days = 30
  key_storage_security_standard   = "FIPS_140_2_LEVEL_3_OR_HIGHER"
  certificate_authority_configuration {
    key_algorithm     = "EC_secp384r1"
    signing_algorithm = "SHA384WITHECDSA"
    subject {
      common_name  = "Reef Internal Root CA"
      organization = "Reef Financial Group"
      country      = "AU"
    }
  }
}

resource "aws_acmpca_certificate_authority" "issuing" {
  provider                        = aws.shared_services
  type                            = "SUBORDINATE"
  usage_mode                      = "GENERAL_PURPOSE"
  permanent_deletion_time_in_days = 30
  key_storage_security_standard   = "FIPS_140_2_LEVEL_3_OR_HIGHER"
  certificate_authority_configuration {
    key_algorithm     = "EC_prime256v1"
    signing_algorithm = "SHA256WITHECDSA"
    subject {
      common_name  = "Reef Internal Issuing CA 1"
      organization = "Reef Financial Group"
      country      = "AU"
    }
  }
}

resource "aws_ram_resource_share" "pca" {
  provider                  = aws.shared_services
  name                      = "lz-private-ca"
  allow_external_principals = false
}

resource "aws_ram_resource_association" "pca" {
  provider           = aws.shared_services
  resource_share_arn = aws_ram_resource_share.pca.arn
  resource_arn       = aws_acmpca_certificate_authority.issuing.arn
}

resource "aws_ram_principal_association" "pca" {
  provider           = aws.shared_services
  resource_share_arn = aws_ram_resource_share.pca.arn
  principal          = data.aws_organizations_organization.this.arn
}

# ---- Quotas applied to every new account at vending ----

resource "aws_servicequotas_template_association" "this" {}

resource "aws_servicequotas_template" "this" {
  for_each     = { for q in var.quota_template : "${q.service_code}/${q.quota_code}/${q.region}" => q }
  aws_region   = each.value.region
  service_code = each.value.service_code
  quota_code   = each.value.quota_code
  value        = each.value.value
  depends_on   = [aws_servicequotas_template_association.this]
}

# ---- Incident evidence in sec-forensics, kept seven years ----

resource "aws_s3_bucket" "forensics" {
  provider            = aws.forensics
  bucket              = "lz-forensics-${local.account_ids["sec-forensics"]}"
  object_lock_enabled = true
}

resource "aws_kms_key" "forensics" {
  provider                = aws.forensics
  description             = "Incident evidence"
  enable_key_rotation     = true
  deletion_window_in_days = 30
}

resource "aws_s3_bucket_server_side_encryption_configuration" "forensics" {
  provider = aws.forensics
  bucket   = aws_s3_bucket.forensics.bucket
  rule {
    bucket_key_enabled = true
    apply_server_side_encryption_by_default {
      sse_algorithm     = "aws:kms"
      kms_master_key_id = aws_kms_key.forensics.arn
    }
  }
}

resource "aws_s3_bucket_object_lock_configuration" "forensics" {
  provider = aws.forensics
  bucket   = aws_s3_bucket.forensics.bucket
  rule {
    default_retention {
      mode  = "COMPLIANCE"
      years = 7
    }
  }
}

resource "aws_s3_bucket_versioning" "forensics" {
  provider = aws.forensics
  bucket   = aws_s3_bucket.forensics.bucket
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_public_access_block" "forensics" {
  provider                = aws.forensics
  bucket                  = aws_s3_bucket.forensics.bucket
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}
# ---- Chain of custody for incident evidence (scripts/custody.py, docs/runbooks/incident-response.md) ----

locals {
  forensics_account = local.account_ids["sec-forensics"]
  evidence_reads    = "lz-evidence-reads"
}

# Signs evidence manifests, so each signature is a CloudTrail event naming the signer. Only the forensics group may sign.
# nosemgrep: terraform.aws.security.aws-kms-no-rotation.aws-kms-no-rotation -- KMS rotates only symmetric encryption keys automatically; this is an asymmetric signing key, and a rotated key would no longer verify past manifests
resource "aws_kms_key" "custody" {
  provider                 = aws.forensics
  description              = "Evidence custody manifests: signing"
  key_usage                = "SIGN_VERIFY"
  customer_master_key_spec = "ECC_NIST_P256"
  deletion_window_in_days  = 30
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      { Sid = "Root", Effect = "Allow", Principal = { AWS = "arn:aws:iam::${local.forensics_account}:root" }, Action = "kms:*", Resource = "*" },
      {
        Sid       = "ForensicsSignAndVerify"
        Effect    = "Allow"
        Principal = { AWS = "arn:aws:iam::${local.forensics_account}:root" }
        Action    = ["kms:Sign", "kms:Verify", "kms:GetPublicKey", "kms:DescribeKey"]
        Resource  = "*"
        Condition = { ArnLike = { "aws:PrincipalArn" = var.forensics_principals } }
      },
      {
        Sid       = "NobodyElseSigns"
        Effect    = "Deny"
        Principal = { AWS = "*" }
        Action    = "kms:Sign"
        Resource  = "*"
        Condition = { ArnNotLike = { "aws:PrincipalArn" = var.forensics_principals } }
      },
    ]
  })
}

resource "aws_kms_alias" "custody" {
  provider      = aws.forensics
  name          = "alias/lz-evidence-custody"
  target_key_id = aws_kms_key.custody.key_id
}

# The Control Tower trail has management events only; this trail records every read of the evidence bucket for Sentinel.
resource "aws_kms_key" "evidence_reads" {
  provider                = aws.forensics
  description             = "Evidence read trail"
  enable_key_rotation     = true
  deletion_window_in_days = 30
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      { Sid = "Root", Effect = "Allow", Principal = { AWS = "arn:aws:iam::${local.forensics_account}:root" }, Action = "kms:*", Resource = "*" },
      {
        Sid       = "CloudTrailEncrypts"
        Effect    = "Allow"
        Principal = { Service = "cloudtrail.amazonaws.com" }
        Action    = ["kms:GenerateDataKey*", "kms:DescribeKey"]
        Resource  = "*"
        Condition = {
          StringEquals = { "aws:SourceArn" = "arn:aws:cloudtrail:${var.home_region}:${local.forensics_account}:trail/${local.evidence_reads}" }
          StringLike   = { "kms:EncryptionContext:aws:cloudtrail:arn" = "arn:aws:cloudtrail:*:${local.forensics_account}:trail/*" }
        }
      },
    ]
  })
}

resource "aws_s3_bucket" "evidence_reads" {
  provider = aws.forensics
  bucket   = "${local.evidence_reads}-${local.forensics_account}"
}

resource "aws_s3_bucket_server_side_encryption_configuration" "evidence_reads" {
  provider = aws.forensics
  bucket   = aws_s3_bucket.evidence_reads.bucket
  rule {
    bucket_key_enabled = true
    apply_server_side_encryption_by_default {
      sse_algorithm     = "aws:kms"
      kms_master_key_id = aws_kms_key.evidence_reads.arn
    }
  }
}

resource "aws_s3_bucket_versioning" "evidence_reads" {
  provider = aws.forensics
  bucket   = aws_s3_bucket.evidence_reads.bucket
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_public_access_block" "evidence_reads" {
  provider                = aws.forensics
  bucket                  = aws_s3_bucket.evidence_reads.bucket
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_policy" "evidence_reads" {
  provider = aws.forensics
  bucket   = aws_s3_bucket.evidence_reads.bucket
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "CloudTrailAclCheck"
        Effect    = "Allow"
        Principal = { Service = "cloudtrail.amazonaws.com" }
        Action    = "s3:GetBucketAcl"
        Resource  = aws_s3_bucket.evidence_reads.arn
        Condition = { StringEquals = { "aws:SourceArn" = "arn:aws:cloudtrail:${var.home_region}:${local.forensics_account}:trail/${local.evidence_reads}" } }
      },
      {
        Sid       = "CloudTrailWrite"
        Effect    = "Allow"
        Principal = { Service = "cloudtrail.amazonaws.com" }
        Action    = "s3:PutObject"
        Resource  = "${aws_s3_bucket.evidence_reads.arn}/AWSLogs/${local.forensics_account}/*"
        Condition = { StringEquals = { "s3:x-amz-acl" = "bucket-owner-full-control", "aws:SourceArn" = "arn:aws:cloudtrail:${var.home_region}:${local.forensics_account}:trail/${local.evidence_reads}" } }
      },
      {
        Sid       = "TlsOnly"
        Effect    = "Deny"
        Principal = { AWS = "*" }
        Action    = "s3:*"
        Resource  = [aws_s3_bucket.evidence_reads.arn, "${aws_s3_bucket.evidence_reads.arn}/*"]
        Condition = { Bool = { "aws:SecureTransport" = "false" } }
      },
    ]
  })
}

resource "aws_cloudtrail" "evidence_reads" {
  provider                      = aws.forensics
  name                          = local.evidence_reads
  s3_bucket_name                = aws_s3_bucket.evidence_reads.bucket
  kms_key_id                    = aws_kms_key.evidence_reads.arn
  enable_log_file_validation    = true
  include_global_service_events = false
  is_multi_region_trail         = false
  advanced_event_selector {
    name = "Reads of incident evidence"
    field_selector {
      field  = "eventCategory"
      equals = ["Data"]
    }
    field_selector {
      field  = "resources.type"
      equals = ["AWS::S3::Object"]
    }
    field_selector {
      field  = "readOnly"
      equals = ["true"]
    }
    field_selector {
      field       = "resources.ARN"
      starts_with = ["arn:aws:s3:::${aws_s3_bucket.forensics.bucket}/"]
    }
  }
  depends_on = [aws_s3_bucket_policy.evidence_reads]
}

# Sentinel's AWS S3 connector reads new trail files from this queue (docs/runbooks/incident-response.md).
resource "aws_sqs_queue" "evidence_reads" {
  provider                  = aws.forensics
  name                      = local.evidence_reads
  sqs_managed_sse_enabled   = true
  message_retention_seconds = 1209600
}

resource "aws_sqs_queue_policy" "evidence_reads" {
  provider  = aws.forensics
  queue_url = aws_sqs_queue.evidence_reads.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid       = "S3Notifies"
      Effect    = "Allow"
      Principal = { Service = "s3.amazonaws.com" }
      Action    = "sqs:SendMessage"
      Resource  = aws_sqs_queue.evidence_reads.arn
      Condition = { ArnEquals = { "aws:SourceArn" = aws_s3_bucket.evidence_reads.arn }, StringEquals = { "aws:SourceAccount" = local.forensics_account } }
    }]
  })
}

resource "aws_s3_bucket_notification" "evidence_reads" {
  provider = aws.forensics
  bucket   = aws_s3_bucket.evidence_reads.bucket
  queue {
    queue_arn     = aws_sqs_queue.evidence_reads.arn
    events        = ["s3:ObjectCreated:*"]
    filter_prefix = "AWSLogs/"
  }
  depends_on = [aws_sqs_queue_policy.evidence_reads]
}

data "aws_organizations_organization" "this" {}
