variable "home_region" {
  description = "Home region, where state lives."
  type        = string
  default     = "ap-southeast-2"
}

variable "state_bucket" {
  description = "Terraform state bucket, from 00-bootstrap."
  type        = string
  default     = "reef-lz-tfstate-syd"
}

variable "commit" {
  description = "Git commit SHA, stamped by the pipeline."
  type        = string
  default     = "local"
}

variable "guardduty_export" {
  description = "Let GuardDuty in sec-security-tooling export findings under guardduty/ in this region's archive bucket. Set before guardduty_export in 40-security."
  type        = bool
  default     = false
}

variable "sentinel" {
  description = "Feed this region's archive to Microsoft Sentinel's AWS S3 connector (decision 0040): the Sentinel workspace ID (GUID), an existing Sentinel OIDC provider ARN if Defender for Cloud made one, the log types, and CloudTrail in Control Tower's bucket (Sydney only, opt-in). Null builds nothing."
  type = object({
    workspace_id      = string
    oidc_provider_arn = optional(string)
    log_types         = optional(set(string), ["vpc_flow", "guardduty"])
    cloudtrail = optional(object({
      bucket_arn  = string
      prefix      = string
      kms_key_arn = string
    }))
  })
  default = null
}
