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
  description = "Regions allowed for restricted (customer) data (GR-08)."
  type        = list(string)
  default     = ["ap-southeast-2", "ap-southeast-4"]
}

variable "state_bucket" {
  description = "Terraform state bucket, from 00-bootstrap."
  type        = string
  default     = "arcvault-lz-tfstate-syd"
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

variable "image_providers" {
  description = "Allowed machine image providers: AWS and the golden image account (infra-shared-services)."
  type        = list(string)
  default     = ["amazon"]
}

variable "approved_services" {
  description = "AWS services risk-assessed under CPS 230 (GR-11). Extended by request."
  type        = list(string)
  default = [
    "access-analyzer", "acm", "acm-pca", "apigateway", "application-autoscaling", "athena", "autoscaling",
    "backup", "bedrock", "bedrock-agentcore", "budgets", "ce", "cloudformation", "cloudfront", "cloudtrail",
    "cloudwatch", "config", "detective", "dynamodb", "ec2", "ecr", "ecs", "eks", "elasticfilesystem",
    "elasticloadbalancing", "events", "fms", "glue", "guardduty", "iam", "inspector2", "kms", "lambda", "logs",
    "macie2", "network-firewall", "networkmanager", "organizations", "ram", "rds", "route53", "route53resolver",
    "s3", "secretsmanager", "securityhub", "securitylake", "shield", "sns", "sqs", "ssm", "sso", "states", "sts",
    "support", "tag", "wafv2", "xray", "health", "account", "controltower", "servicecatalog", "identitystore",
    "auditmanager", "ds", "ram", "resource-groups", "cloudshell", "trustedadvisor", "pricing", "cur",
  ]
}

variable "approved_model_arns" {
  description = "Approved Bedrock foundation models and inference profiles (GR-13), regional only."
  type        = list(string)
  default = [
    "arn:aws:bedrock:ap-southeast-2::foundation-model/anthropic.claude-*",
    "arn:aws:bedrock:ap-southeast-4::foundation-model/anthropic.claude-*",
    "arn:aws:bedrock:ap-southeast-2::foundation-model/amazon.titan-embed-*",
    "arn:aws:bedrock:ap-southeast-2:*:inference-profile/au.*",
    "arn:aws:bedrock:ap-southeast-4:*:inference-profile/au.*",
    "arn:aws:bedrock:ap-southeast-2:*:application-inference-profile/*",
  ]
}

variable "bedrock_guardrail" {
  description = "Org-wide Bedrock guardrail (from infra-ai-platform) applied by the Bedrock policy."
  type = object({
    arn     = string
    version = string
  })
  default = {
    arn     = "arn:aws:bedrock:ap-southeast-2:200000000013:guardrail/lz-default"
    version = "1"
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
