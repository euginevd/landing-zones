variable "team" {
  description = "Team code."
  type        = string
}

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

variable "github_owner" {
  description = "GitHub organisation for team repos."
  type        = string
  default     = "arcvault"
}

variable "subnet_prefix_length" {
  description = "Team subnet size from the environment range."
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
