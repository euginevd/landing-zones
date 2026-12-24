variable "name" {
  description = "Account name, app-env (from shared/naming)."
  type        = string
}

variable "email_domain" {
  description = "Domain for account root emails; each account gets aws+<name>@<domain>, a shared mailbox."
  type        = string
  default     = "reef.example.com"
}

variable "ou_id" {
  description = "OU the account is created in. It must be registered with Control Tower, so the account is enrolled on arrival."
  type        = string
}

variable "tags" {
  description = "The seven mandatory tags, plus backup."
  type        = map(string)
}

variable "backup_tier" {
  description = "Backup tier tag for the account (tier-critical, tier-important or tier-standard)."
  type        = string
  validation {
    condition     = contains(["tier-critical", "tier-important", "tier-standard"], var.backup_tier)
    error_message = "backup_tier must be tier-critical, tier-important or tier-standard."
  }
}

variable "monthly_budget_usd" {
  description = "Monthly budget in USD, the currency AWS cost data is kept in. Alerts go out at 80% (forecast and actual) and 100% (actual)."
  type        = number
}

variable "budget_emails" {
  description = "Who gets budget alerts: the team's and the cost centre owner's mailboxes."
  type        = list(string)
}

variable "contacts" {
  description = "Team mailboxes for AWS security, billing and operations notices, and the phone AWS can call."
  type = object({
    security   = string
    billing    = string
    operations = string
    phone      = string
  })
  validation {
    condition     = alltrue([for e in [var.contacts.security, var.contacts.billing, var.contacts.operations] : can(regex("^[^@\\s]+@[^@\\s]+\\.[^@\\s]+$", e))])
    error_message = "Each contact must be an email address."
  }
  validation {
    condition     = can(regex("^\\+[0-9 ]{8,20}$", var.contacts.phone))
    error_message = "phone must be in international format, such as +61 2 5550 1234."
  }
}

variable "data_residency_policy_id" {
  description = "GR-08 data residency SCP, attached when the account holds customer data or its class is confidential or restricted. Null to skip."
  type        = string
  default     = null
}

variable "decommission" {
  description = "Date (YYYY-MM-DD) decommissioning starts, or null. The account moves to Suspended, then closes after the hold."
  type        = string
  default     = null
  validation {
    condition     = var.decommission == null || can(formatdate("YYYY", "${var.decommission}T00:00:00Z"))
    error_message = "decommission is a date such as 2027-03-01."
  }
}

variable "hold_days" {
  description = "Days in Suspended before the account is closed."
  type        = number
  default     = 30
}

variable "suspended_ou_id" {
  description = "Suspended OU, for decommissioned accounts."
  type        = string
}

variable "ai_cap" {
  description = "Stops the account's AI calls at 100% of its budget: the kill switch SCP, the role AWS Budgets attaches it with, and whether that happens without approval. Null for none."
  type = object({
    policy_id = string
    role_arn  = string
    automatic = bool
  })
  default = null
}
