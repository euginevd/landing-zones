variable "home_region" {
  description = "Home region (Sydney)."
  type        = string
  default     = "ap-southeast-2"
}

variable "regions" {
  description = "Allowed regions: Sydney, Melbourne and Singapore (GR-01)."
  type        = list(string)
  default     = ["ap-southeast-2", "ap-southeast-4", "ap-southeast-1"]
}

variable "australian_regions" {
  description = "Regions allowed for confidential and restricted data (GR-08)."
  type        = list(string)
  default     = ["ap-southeast-2", "ap-southeast-4"]
}

variable "state_bucket" {
  description = "Terraform state bucket, from 00-bootstrap."
  type        = string
  default     = "reef-lz-tfstate-syd"
}

variable "deploy_role_patterns" {
  description = "Roles allowed to write outside Sandbox (GR-05): the pipeline deploy roles and break-glass."
  type        = list(string)
  default = [
    "arn:aws:iam::*:role/lz-deploy",
    "arn:aws:iam::*:role/*-deploy",
    "arn:aws:iam::*:role/lz-break-glass",
    "arn:aws:iam::*:role/AWSControlTowerExecution",
    "arn:aws:iam::*:role/aws-reserved/sso.amazonaws.com/*/AWSReservedSSO_lz-break-glass_*",
    "arn:aws:iam::*:role/stacksets-exec-*",
    "arn:aws:iam::*:role/aws-service-role/*",
  ]
}

variable "identity_admin_roles" {
  description = "Roles that may change pipeline roles and OIDC providers (GR-05): the platform deploy role, vending and break-glass. Team deploy roles are left out so they can't widen their own trust."
  type        = list(string)
  default = [
    "arn:aws:iam::*:role/lz-deploy",
    "arn:aws:iam::*:role/lz-break-glass",
    "arn:aws:iam::*:role/AWSControlTowerExecution",
    "arn:aws:iam::*:role/aws-reserved/sso.amazonaws.com/*/AWSReservedSSO_lz-break-glass_*",
    "arn:aws:iam::*:role/stacksets-exec-*",
  ]
  validation {
    condition     = !anytrue([for r in var.identity_admin_roles : strcontains(r, "*-deploy")])
    error_message = "Team deploy roles (*-deploy) must not be identity admins, or they could widen their own trust."
  }
}

variable "image_providers" {
  description = "Allowed machine image providers: AWS and the golden image account (infra-shared-services)."
  type        = list(string)
  default     = ["amazon"]
}

variable "approved_services" {
  description = "AWS services risk-assessed under CPS 230 (GR-11). Extended by request."
  type        = list(string)
  default = [
    "access-analyzer", "acm", "acm-pca", "apigateway", "appconfig", "application-autoscaling", "athena", "autoscaling",
    "backup", "bedrock", "bedrock-agentcore", "budgets", "ce", "cloudformation", "cloudfront", "cloudtrail",
    "cloudwatch", "cognito-idp", "config", "detective", "dsql", "dynamodb", "ec2", "ecr", "ecs", "eks", "elasticfilesystem",
    "elasticloadbalancing", "events", "fms", "glue", "guardduty", "iam", "inspector2", "kms", "lambda", "logs",
    "macie2", "network-firewall", "networkmanager", "organizations", "ram", "rds", "route53", "route53resolver",
    "s3", "s3vectors", "secretsmanager", "securityhub", "securitylake", "shield", "sns", "sqs", "ssm", "sso", "states", "sts",
    "support", "tag", "textract", "wafv2", "xray", "health", "account", "controltower", "servicecatalog", "identitystore",
    "auditmanager", "ds", "ram", "resource-groups", "cloudshell", "trustedadvisor", "pricing", "cur",
  ]
}

variable "approved_model_arns" {
  description = "Approved Bedrock models (GR-13, decision aws/0025): exact versions of Claude Haiku, Sonnet and Opus through the Australian profiles, and Titan Text Embeddings V2 in Sydney. Application profiles stay open because AWS also checks the model behind them."
  type        = list(string)
  default = [
    "arn:aws:bedrock:ap-southeast-2::foundation-model/anthropic.claude-haiku-5-5",
    "arn:aws:bedrock:ap-southeast-4::foundation-model/anthropic.claude-haiku-5-5",
    "arn:aws:bedrock:ap-southeast-2::foundation-model/anthropic.claude-sonnet-5-5",
    "arn:aws:bedrock:ap-southeast-4::foundation-model/anthropic.claude-sonnet-5-5",
    "arn:aws:bedrock:ap-southeast-2::foundation-model/anthropic.claude-opus-5-5",
    "arn:aws:bedrock:ap-southeast-4::foundation-model/anthropic.claude-opus-5-5",
    "arn:aws:bedrock:ap-southeast-2::foundation-model/amazon.titan-embed-text-v2:0",
    "arn:aws:bedrock:ap-southeast-2:*:inference-profile/au.anthropic.claude-haiku-5-5",
    "arn:aws:bedrock:ap-southeast-4:*:inference-profile/au.anthropic.claude-haiku-5-5",
    "arn:aws:bedrock:ap-southeast-2:*:inference-profile/au.anthropic.claude-sonnet-5-5",
    "arn:aws:bedrock:ap-southeast-4:*:inference-profile/au.anthropic.claude-sonnet-5-5",
    "arn:aws:bedrock:ap-southeast-2:*:inference-profile/au.anthropic.claude-opus-5-5",
    "arn:aws:bedrock:ap-southeast-4:*:inference-profile/au.anthropic.claude-opus-5-5",
    "arn:aws:bedrock:ap-southeast-2:*:application-inference-profile/*",
    "arn:aws:bedrock:ap-southeast-4:*:application-inference-profile/*",
  ]
  validation {
    condition     = alltrue([for a in var.approved_model_arns : !strcontains(split("/", a)[1], "*") if !strcontains(a, ":application-inference-profile/")])
    error_message = "Name each approved model and Australian profile by its exact version, with no wildcard."
  }
}

variable "control_tower_controls" {
  description = "Control Tower managed controls enabled on Workloads, applied before custom guardrails."
  type        = list(string)
  default = [
    "AWS-GR_ENCRYPTED_VOLUMES",
    "AWS-GR_RDS_INSTANCE_PUBLIC_ACCESS_CHECK",
    "AWS-GR_RDS_STORAGE_ENCRYPTED",
    "AWS-GR_RESTRICTED_SSH",
    "AWS-GR_RESTRICT_ROOT_USER",
    "AWS-GR_RESTRICT_ROOT_USER_ACCESS_KEYS",
    "AWS-GR_ROOT_ACCOUNT_MFA_ENABLED",
    "AWS-GR_S3_BUCKET_PUBLIC_READ_PROHIBITED",
    "AWS-GR_S3_BUCKET_PUBLIC_WRITE_PROHIBITED",
  ]
}

variable "commit" {
  description = "Git commit SHA, stamped by the pipeline."
  type        = string
  default     = "local"
}

variable "quota_template" {
  description = "Service quotas raised in every new account at vending."
  type = list(object({
    service_code = string
    quota_code   = string
    region       = string
    value        = number
  }))
  default = [
    { service_code = "ec2", quota_code = "L-1216C47A", region = "ap-southeast-2", value = 256 },
    { service_code = "vpc", quota_code = "L-F678F1CE", region = "ap-southeast-2", value = 10 },
    { service_code = "lambda", quota_code = "L-B99A9384", region = "ap-southeast-2", value = 3000 },
  ]
}

variable "break_glass_alert_email" {
  description = "Security team mailbox that break-glass alarms go to. Fictional."
  type        = string
  default     = "security-alerts@reef.example.com"
}

variable "audit_manager" {
  description = "Collect evidence with AWS Audit Manager. Only for a bank that set it up before AWS closed it to new accounts on 30 April 2026. Its report bucket then needs the KMS key set in Audit Manager (decision aws/0018)."
  type        = bool
  default     = false
}

variable "ai_suspended_accounts" {
  description = "Accounts whose AI agents are stopped (GR-13 kill switch, docs/runbooks/ai-kill-switch.md). Empty in normal running."
  type        = list(string)
  default     = []
  validation {
    condition     = alltrue([for id in var.ai_suspended_accounts : can(regex("^[0-9]{12}$", id))])
    error_message = "ai_suspended_accounts takes 12-digit account IDs."
  }
}

variable "enforce_app_code_tag" {
  description = "GR-07 app-code check: the app tag must be a four-letter app code (decision 0060). Off until the platform owner switches it on."
  type        = bool
  default     = false
}

variable "mpa_approval_team_arn" {
  description = "Multi-party approval team for the air-gapped vault, created by hand in the recovery organisation and shared through RAM. Null until the ceremony is done."
  type        = string
  default     = null
  validation {
    condition     = var.mpa_approval_team_arn == null || can(regex("^arn:aws:mpa:us-east-1:[0-9]{12}:approval-team/[A-Za-z0-9-]+$", var.mpa_approval_team_arn))
    error_message = "mpa_approval_team_arn must be an approval team ARN in us-east-1."
  }
}

variable "enforce_company_perimeter" {
  description = "GR-12 company perimeter: attaches each company's perimeter policy to its Restricted accounts (decision aws/0028). Off until it has been tried on a Policy Staging account."
  type        = bool
  default     = false
}

variable "guardduty_export" {
  description = "Export GuardDuty findings to each region's log archive bucket (Sydney's for Singapore) under guardduty/, for Sentinel's AWS S3 connector (decision 0040). Set guardduty_export in 30-logging first, so the bucket lets GuardDuty write."
  type        = bool
  default     = false
}

variable "forensics_principals" {
  description = "Role ARN patterns of the forensics group, the only principals that may sign evidence manifests: SecOps through the lz-security permission set."
  type        = list(string)
  default     = ["arn:aws:iam::*:role/aws-reserved/sso.amazonaws.com/*/AWSReservedSSO_lz-security_*"]
  validation {
    condition     = length(var.forensics_principals) > 0 && alltrue([for p in var.forensics_principals : startswith(p, "arn:aws:iam::") && !strcontains(p, "deploy") && !endswith(p, ":role/*")])
    error_message = "forensics_principals takes IAM role ARN patterns: never empty, never a deploy role, never every role."
  }
}
