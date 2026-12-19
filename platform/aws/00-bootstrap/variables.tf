variable "home_region" {
  description = "Control Tower home region (Sydney)."
  type        = string
  default     = "ap-southeast-2"
}

variable "governed_regions" {
  description = "Regions governed by Control Tower: Sydney, Melbourne and Singapore."
  type        = list(string)
  default     = ["ap-southeast-2", "ap-southeast-4", "ap-southeast-1"]
}

variable "github_repository" {
  description = "This repo, the only one the pipeline roles trust."
  type        = string
  default     = "euginevd/landing-zones"
}

variable "email_domain" {
  description = "Domain for account root emails. Fictional."
  type        = string
  default     = "arcvault.com.au"
}

variable "state_bucket_name" {
  description = "Name of the Terraform state bucket."
  type        = string
  default     = "arcvault-lz-tfstate-syd"
}

variable "log_retention_days" {
  description = "Control Tower log retention: seven years."
  type        = number
  default     = 2557
}

variable "commit" {
  description = "Git commit SHA, stamped by the pipeline."
  type        = string
  default     = "local"
}
