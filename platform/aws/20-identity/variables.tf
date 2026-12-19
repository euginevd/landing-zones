variable "home_region" {
  description = "Home region (Sydney)."
  type        = string
  default     = "ap-southeast-2"
}

variable "replica_region" {
  description = "Identity Center replica region (Melbourne)."
  type        = string
  default     = "ap-southeast-4"
}

variable "governed_regions" {
  description = "Regions the break-glass alarm covers."
  type        = list(string)
  default     = ["ap-southeast-2", "ap-southeast-4", "ap-southeast-1"]
}

variable "state_bucket" {
  description = "Terraform state bucket, from 00-bootstrap."
  type        = string
  default     = "arcvault-lz-tfstate-syd"
}

variable "security_alert_email" {
  description = "Security team address for break-glass alarms. Fictional."
  type        = string
  default     = "security-alerts@arcvault.com.au"
}

variable "human_session" {
  description = "Session length for people (ISO 8601). Kept short; AWS's 90-day sign-in option is not used."
  type        = string
  default     = "PT8H"
}

variable "admin_session" {
  description = "Session length for admin permission sets (ISO 8601)."
  type        = string
  default     = "PT4H"
}

variable "enable_managed_ad" {
  description = "Build AWS Managed Microsoft AD in infra-identity (phase two, needs layer 50's network)."
  type        = bool
  default     = false
}

variable "managed_ad" {
  description = "Managed AD settings when enable_managed_ad is true. The admin password comes from Vault at apply time."
  type = object({
    domain_name     = string
    vpc_id          = string
    subnet_ids      = list(string)
    onprem_domain   = string
    onprem_dns_ips  = list(string)
    admin_password  = string
    trust_password  = string
    trust_direction = optional(string, "Two-Way")
  })
  default   = null
  sensitive = true
}

variable "commit" {
  description = "Git commit SHA, stamped by the pipeline."
  type        = string
  default     = "local"
}
