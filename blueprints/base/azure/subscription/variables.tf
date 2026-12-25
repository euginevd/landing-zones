variable "app" {
  description = "App code."
  type        = string
}

variable "environment" {
  description = "sbx, dev, test or prod."
  type        = string
}

variable "region" {
  description = "Primary region folder: sydney, melbourne or singapore."
  type        = string
}

variable "company" {
  description = "Company in the group that owns the app, from the request: bank, travel, health or group. Becomes the company tag."
  type        = string
}

variable "cost_centre" {
  description = "Cost centre, cc- and four digits."
  type        = string
}

variable "data_class" {
  description = "Data classification."
  type        = string
}

variable "criticality" {
  description = "critical, important or standard; sets the backup tier."
  type        = string
}

variable "internet_facing" {
  description = "Approved internet-facing app (Online management group)."
  type        = bool
  default     = false
}

variable "ticket" {
  description = "ServiceNow request number."
  type        = string
}

variable "monthly_budget" {
  description = "Monthly budget in the billing currency."
  type        = number
}

variable "budget_emails" {
  description = "Budget alert contacts."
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

variable "github_owner" {
  description = "GitHub organisation for team repos."
  type        = string
  default     = "reef"
}

variable "vnet_prefix_length" {
  description = "Team VNet size from the IPAM pool."
  type        = number
  default     = 22
}

variable "decommission" {
  description = "Decommission request date, or null."
  type        = string
  default     = null
}

variable "commit" {
  description = "Git commit SHA, stamped by the pipeline."
  type        = string
  default     = "local"
}

variable "owner" {
  description = "Owning team's group ID from the CMDB, for the owner tag. Null means <app>-owners."
  type        = string
  default     = null
}
