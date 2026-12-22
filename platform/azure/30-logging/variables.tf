variable "ops_retention_days" {
  description = "Interactive retention in the operations workspace."
  type        = number
  default     = 90
}

variable "security_retention_days" {
  description = "Interactive retention in the Sentinel workspace; the seven-year copy is in immutable storage."
  type        = number
  default     = 365
}

variable "archive_retention_days" {
  description = "Immutable retention for the log archive: seven years."
  type        = number
  default     = 2557
}

variable "commit" {
  description = "Git commit SHA, stamped by the pipeline."
  type        = string
  default     = "local"
}

variable "setup_ips" {
  description = "Public IPv4 addresses allowed in for the first build only, before the private endpoints exist. Empty means private only."
  type        = list(string)
  default     = []
  validation {
    condition     = alltrue([for ip in var.setup_ips : can(regex("^[0-9]{1,3}(\\.[0-9]{1,3}){3}$", ip))])
    error_message = "List single addresses, not ranges."
  }
}

variable "aws_feeds" {
  description = "AWS feeds for Sentinel's S3 connector, copied from each AWS 30-logging region's sentinel_feed output: region code (syd, mel, sgp) => role ARN and queue URL per log type. Empty for none."
  type = map(object({
    role_arn = string
    sqs_urls = map(string)
  }))
  default = {}
  validation {
    condition     = alltrue([for f in values(var.aws_feeds) : alltrue([for t in keys(f.sqs_urls) : contains(["vpc_flow", "guardduty", "cloudtrail"], t)])])
    error_message = "Log types are vpc_flow, guardduty and cloudtrail."
  }
  validation {
    condition     = alltrue([for f in values(var.aws_feeds) : can(regex("^arn:aws:iam::[0-9]{12}:role/OIDC_", f.role_arn))])
    error_message = "Sentinel's connector needs an IAM role whose name starts with OIDC_."
  }
}

variable "evidence_readers" {
  description = "Who may read incident evidence without an alert: the forensics group's Entra groups (matched through UEBA's IdentityInfo) and its AWS permission set role."
  type = object({
    entra_groups = list(string)
    aws_role     = string
  })
  default = {
    entra_groups = ["cld-security", "cld-security-eligible"]
    aws_role     = "AWSReservedSSO_lz-security_"
  }
  validation {
    condition     = length(var.evidence_readers.entra_groups) > 0 && startswith(var.evidence_readers.aws_role, "AWSReservedSSO_")
    error_message = "evidence_readers needs at least one Entra group and an Identity Center permission set role prefix."
  }
}

variable "evidence_stores" {
  description = "The forensics stores built in each cloud's 40-security: the AWS bucket prefix, the Azure storage account and the GCP bucket suffix."
  type = object({
    aws_bucket_prefix = string
    azure_account     = string
    gcp_bucket_suffix = string
  })
  default = {
    aws_bucket_prefix = "lz-forensics-"
    azure_account     = "reeflzforensicssyd"
    gcp_bucket_suffix = "-sec-forensics-evidence"
  }
}
