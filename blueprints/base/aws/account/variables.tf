variable "app" {
  description = "App code."
  type        = string
}

variable "environment" {
  description = "Environment code: sbx, dev, test or prod."
  type        = string
}

variable "company" {
  description = "Company in the group that owns the app, from the request: bank, travel, health or group. Becomes the company tag."
  type        = string
}

variable "cost_centre" {
  description = "Cost centre."
  type        = string
}

variable "data_class" {
  description = "Data classification."
  type        = string
}

variable "criticality" {
  description = "critical, important or standard."
  type        = string
}

variable "customer_data" {
  description = "Holds Australian customer data: attaches GR-08, as the confidential and restricted classes do."
  type        = bool
}

variable "ticket" {
  description = "ServiceNow request number."
  type        = string
}

variable "monthly_budget_usd" {
  description = "Monthly budget for this environment."
  type        = number
}

variable "budget_emails" {
  description = "Budget alert recipients."
  type        = list(string)
}

variable "contacts" {
  description = "Provider notice contacts from the request: security, billing and operations mailboxes, and a phone number."
  type = object({
    security   = string
    billing    = string
    operations = string
    phone      = string
  })
}

variable "decommission" {
  description = "Date decommissioning starts, or null: Suspended OU, then closed after the hold."
  type        = string
  default     = null
}

variable "state_bucket" {
  description = "Platform state bucket."
  type        = string
  default     = "reef-lz-tfstate-syd"
}

variable "home_region" {
  description = "Home region."
  type        = string
  default     = "ap-southeast-2"
}

variable "commit" {
  description = "Git commit SHA, set by the pipeline."
  type        = string
  default     = "local"
}

variable "owner" {
  description = "Owning team's group ID from the CMDB, for the owner tag. Null means <app>-owners."
  type        = string
  default     = null
}
