variable "account_id" {
  description = "The sec-log-archive account ID."
  type        = string
}

variable "region" {
  description = "AWS region for this slice of the log archive."
  type        = string
}

variable "region_code" {
  description = "Three-letter region code (syd, mel, sgp), for names."
  type        = string
}

variable "org_id" {
  description = "AWS Organizations ID; only the org may deliver logs."
  type        = string
}

variable "retention_years" {
  description = "Object Lock retention: seven years."
  type        = number
  default     = 7
}

variable "security_lake_retention_days" {
  description = "Security Lake keeps a searchable year; the seven-year record is in Control Tower's bucket and this archive (decision 0066)."
  type        = number
  default     = 365
}

variable "security_lake_sources" {
  description = "Security Lake native sources collected from every account in this region."
  type        = list(string)
  default     = ["CLOUD_TRAIL_MGMT", "VPC_FLOW", "ROUTE53", "SH_FINDINGS", "LAMBDA_EXECUTION", "S3_DATA", "EKS_AUDIT", "WAF"]
}

variable "security_lake_source_version" {
  description = "Security Lake source version."
  type        = string
  default     = "2.0"
}

variable "meta_store_manager_role_arn" {
  description = "Security Lake meta store manager role (created once, in the Sydney folder)."
  type        = string
}

variable "replicate_to" {
  description = "Regions Security Lake replicates this region's data to (Melbourne for Sydney). Empty for none."
  type        = list(string)
  default     = []
}

variable "replication_role_arn" {
  description = "Role Security Lake uses to replicate. Required when replicate_to is set."
  type        = string
  default     = null
}

variable "guardduty_account_id" {
  description = "GuardDuty delegated admin (sec-security-tooling). Set, its detectors may export findings under guardduty/ in this bucket. Null for none."
  type        = string
  default     = null
  validation {
    condition     = var.guardduty_account_id == null || can(regex("^[0-9]{12}$", var.guardduty_account_id))
    error_message = "guardduty_account_id takes a 12-digit account ID."
  }
}

variable "central_for_regions" {
  description = "Other regions whose logs land here because they have no archive of their own (Singapore, in Sydney; decision 0084). GuardDuty in them may export here, and CloudWatch Logs copies made from them are encrypted with the archive key."
  type        = list(string)
  default     = []
}

variable "sentinel" {
  description = "Microsoft Sentinel's AWS S3 connector (decision 0040): the workspace ID (GUID), an existing Sentinel OIDC provider ARN (null creates it; create it once per account), the log types read from this bucket, and an opt-in CloudTrail bucket. Null builds nothing."
  type = object({
    workspace_id      = string
    oidc_provider_arn = optional(string)
    log_types         = optional(set(string), ["vpc_flow", "guardduty"])
    prefixes          = optional(map(string), {})
    cloudtrail = optional(object({
      bucket_arn  = string
      prefix      = string
      kms_key_arn = string
    }))
  })
  default = null
  validation {
    condition     = var.sentinel == null || can(regex("^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$", var.sentinel.workspace_id))
    error_message = "sentinel.workspace_id is the Log Analytics workspace ID, a lower-case GUID."
  }
  validation {
    condition     = var.sentinel == null || alltrue([for t in try(var.sentinel.log_types, []) : contains(["vpc_flow", "guardduty"], t)])
    error_message = "sentinel.log_types takes vpc_flow and guardduty; CloudTrail is the separate cloudtrail input."
  }
  validation {
    condition     = var.sentinel == null || alltrue([for p in values(try(var.sentinel.prefixes, {})) : can(regex("^[a-z0-9][a-z0-9/_-]*/$", p))])
    error_message = "Each sentinel prefix is a folder ending in /."
  }
}
