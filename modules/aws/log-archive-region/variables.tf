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
