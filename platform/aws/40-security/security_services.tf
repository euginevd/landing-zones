# Security services, all run from sec-security-tooling as the one delegated admin (AWS SRA).
# Delegation itself happens in layer 10. Each service is on in every account and allowed region.

locals {
  regions = toset(var.regions)
  guardduty_features = {
    S3_DATA_EVENTS         = []
    EKS_AUDIT_LOGS         = []
    EBS_MALWARE_PROTECTION = []
    RDS_LOGIN_EVENTS       = []
    LAMBDA_NETWORK_LOGS    = []
    RUNTIME_MONITORING     = ["EKS_ADDON_MANAGEMENT", "ECS_FARGATE_AGENT_MANAGEMENT", "EC2_AGENT_MANAGEMENT"]
  }
  guardduty_feature_region = merge([
    for r in var.regions : { for f, extra in local.guardduty_features : "${r}|${f}" => { region = r, feature = f, extra = extra } }
  ]...)
}

# --- Security Hub (the unified version) with Security Hub CSPM, central configuration ---
resource "aws_securityhub_account_v2" "this" {
  provider = aws.security
  for_each = local.regions
  region   = each.value
}

resource "aws_securityhub_aggregator_v2" "this" {
  provider            = aws.security
  region_linking_mode = "SPECIFIED_REGIONS"
  linked_regions      = [for r in var.regions : r if r != var.home_region]
  depends_on          = [aws_securityhub_account_v2.this]
}

resource "aws_securityhub_organization_configuration" "this" {
  provider              = aws.security
  auto_enable           = false
  auto_enable_standards = "NONE"
  organization_configuration {
    configuration_type = "CENTRAL"
  }
  depends_on = [aws_securityhub_aggregator_v2.this]
}

resource "aws_securityhub_configuration_policy" "baseline" {
  provider    = aws.security
  name        = "lz-baseline"
  description = "Security Hub CSPM on with AWS Foundational Security Best Practices and CIS, every account"
  configuration_policy {
    service_enabled = true
    enabled_standard_arns = [
      "arn:aws:securityhub:${var.home_region}::standards/aws-foundational-security-best-practices/v/1.0.0",
      "arn:aws:securityhub:${var.home_region}::standards/cis-aws-foundations-benchmark/v/5.0.0",
    ]
    security_controls_configuration {
      disabled_control_identifiers = []
    }
  }
  depends_on = [aws_securityhub_organization_configuration.this]
}

resource "aws_securityhub_configuration_policy_association" "root" {
  provider  = aws.security
  target_id = local.root_id
  policy_id = aws_securityhub_configuration_policy.baseline.id
}

# --- GuardDuty with every protection plan ---
resource "aws_guardduty_detector" "this" {
  provider                     = aws.security
  for_each                     = local.regions
  region                       = each.value
  enable                       = true
  finding_publishing_frequency = "FIFTEEN_MINUTES"
}

resource "aws_guardduty_organization_configuration" "this" {
  provider                         = aws.security
  for_each                         = local.regions
  region                           = each.value
  detector_id                      = aws_guardduty_detector.this[each.value].id
  auto_enable_organization_members = "ALL"
}

resource "aws_guardduty_organization_configuration_feature" "this" {
  provider    = aws.security
  for_each    = local.guardduty_feature_region
  region      = each.value.region
  detector_id = aws_guardduty_detector.this[each.value.region].id
  name        = each.value.feature
  auto_enable = "ALL"
  dynamic "additional_configuration" {
    for_each = each.value.extra
    content {
      name        = additional_configuration.value
      auto_enable = "ALL"
    }
  }
}

# --- Inspector: EC2, container images and Lambda ---
resource "aws_inspector2_organization_configuration" "this" {
  provider = aws.security
  for_each = local.regions
  region   = each.value
  auto_enable {
    ec2         = true
    ecr         = true
    lambda      = true
    lambda_code = true
  }
}

# --- Macie: customer data in S3 ---
resource "aws_macie2_account" "this" {
  provider                     = aws.security
  for_each                     = local.regions
  region                       = each.value
  finding_publishing_frequency = "FIFTEEN_MINUTES"
  status                       = "ENABLED"
}

resource "aws_macie2_organization_configuration" "this" {
  provider    = aws.security
  for_each    = local.regions
  region      = each.value
  auto_enable = true
  depends_on  = [aws_macie2_account.this]
}

# --- Detective ---
resource "aws_detective_graph" "this" {
  provider = aws.security
  for_each = local.regions
  region   = each.value
}

resource "aws_detective_organization_configuration" "this" {
  provider    = aws.security
  for_each    = local.regions
  region      = each.value
  auto_enable = true
  graph_arn   = aws_detective_graph.this[each.value].graph_arn
}

# --- IAM Access Analyzer: external and unused access ---
resource "aws_accessanalyzer_analyzer" "external" {
  provider      = aws.security
  for_each      = local.regions
  region        = each.value
  analyzer_name = "lz-org-external-access"
  type          = "ORGANIZATION"
}

resource "aws_accessanalyzer_analyzer" "unused" {
  provider      = aws.security
  analyzer_name = "lz-org-unused-access"
  type          = "ORGANIZATION_UNUSED_ACCESS"
  configuration {
    unused_access {
      unused_access_age = 90
    }
  }
}

# --- AWS Config conformance packs: APRA CPS 234 and ASD Essentials, with GR-04 and GR-14 ---
resource "aws_config_organization_conformance_pack" "apra_asd" {
  provider      = aws.security
  for_each      = local.regions
  region        = each.value
  name          = "lz-apra-asd-essentials"
  template_body = file("${local.guardrails}/conformance/apra-asd-essentials.yaml")
}

# GR-07 app-code check, detective: tag policies can't match a pattern. Off until var.enforce_app_code_tag is on (decision 0060).
resource "aws_config_organization_custom_policy_rule" "app_code" {
  provider       = aws.security
  for_each       = var.enforce_app_code_tag ? local.regions : toset([])
  region         = each.value
  name           = "lz-gr07-app-code"
  description    = "GR-07 The app tag is a four-letter app code"
  policy_runtime = "guard-2.x.x"
  policy_text    = file("${local.guardrails}/app-code.guard")
  trigger_types  = ["ConfigurationItemChangeNotification"]
}

# --- GuardDuty findings to the log archive, read by Sentinel (decision 0040) ---
locals {
  # The 30-logging folder that holds each region's archive. Singapore has none, so its findings go to Sydney (decision 0084).
  archive_folders = { "ap-southeast-2" = "sydney", "ap-southeast-4" = "melbourne", "ap-southeast-1" = "sydney" }
}

data "terraform_remote_state" "logging" {
  for_each = var.guardduty_export ? local.regions : toset([])
  backend  = "s3"
  config = {
    bucket       = var.state_bucket
    key          = "platform/aws/30-logging/${local.archive_folders[each.value]}.tfstate"
    region       = var.home_region
    use_lockfile = true
  }
}

resource "aws_guardduty_publishing_destination" "log_archive" {
  provider         = aws.security
  for_each         = data.terraform_remote_state.logging
  region           = each.key
  detector_id      = aws_guardduty_detector.this[each.key].id
  destination_type = "S3"
  destination_arn  = "arn:aws:s3:::${each.value.outputs.log_bucket_name}/guardduty"
  kms_key_arn      = each.value.outputs.log_kms_key_arn
}
