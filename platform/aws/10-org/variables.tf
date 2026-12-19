variable "home_region" {
  description = "Control Tower home region."
  type        = string
  default     = "ap-southeast-2"
}

variable "state_bucket" {
  description = "Terraform state bucket, from 00-bootstrap."
  type        = string
  default     = "arcvault-lz-tfstate-syd"
}

variable "email_domain" {
  description = "Domain for account root emails. Fictional."
  type        = string
  default     = "arcvault.com.au"
}

variable "control_tower_baseline_version" {
  description = "AWSControlTowerBaseline version matching landing zone 4.0."
  type        = string
  default     = "5.0"
}

variable "commit" {
  description = "Git commit SHA, stamped by the pipeline."
  type        = string
  default     = "local"
}

variable "finops_email" {
  description = "FinOps team mailbox for cost anomaly alerts."
  type        = string
  default     = "finops@arcvault.com.au"
}

variable "org_monthly_budget_usd" {
  description = "Whole-organisation monthly budget."
  type        = number
  default     = 250000
}
