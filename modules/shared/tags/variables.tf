variable "app" {
  description = "App code from the CMDB: exactly four lowercase letters, for example amla."
  type        = string
  validation {
    condition     = can(regex("^[a-z]{4}$", var.app))
    error_message = "app must be exactly four lowercase letters."
  }
}

variable "owner" {
  description = "Owning team's group ID from the CMDB, for example amla-owners. Never an email."
  type        = string
  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,29}[a-z0-9]$", var.owner))
    error_message = "owner must be a group ID of 3 to 31 lowercase letters, digits or dashes."
  }
}

variable "company" {
  description = "Company in the group that owns the resource, from the request. The platform's own resources use group."
  type        = string
  default     = "group"
  validation {
    condition     = can(regex("^[a-z]{3,12}$", var.company))
    error_message = "company must be 3 to 12 lowercase letters."
  }
}

variable "cost_centre" {
  description = "Cost centre, cc- and four digits."
  type        = string
  validation {
    condition     = can(regex("^cc-[0-9]{4}$", var.cost_centre))
    error_message = "cost_centre must look like cc-4521."
  }
}

variable "environment" {
  description = "Environment code: sbx, dev, test or prod."
  type        = string
  validation {
    condition     = contains(["sbx", "dev", "test", "prod"], var.environment)
    error_message = "environment must be sbx, dev, test or prod."
  }
}

variable "data_class" {
  description = "Data classification: public, internal, confidential or restricted."
  type        = string
  validation {
    condition     = contains(["public", "internal", "confidential", "restricted"], var.data_class)
    error_message = "data_class must be public, internal, confidential or restricted."
  }
}

variable "criticality" {
  description = "Criticality: critical, important or standard."
  type        = string
  validation {
    condition     = contains(["critical", "important", "standard"], var.criticality)
    error_message = "criticality must be critical, important or standard."
  }
}

variable "repo" {
  description = "Repo the resources are deployed from. Stamped by the pipeline."
  type        = string
  default     = "landing-zones"
}

variable "commit" {
  description = "Git commit SHA the resources are deployed from. Stamped by the pipeline; 'local' outside it."
  type        = string
  default     = "local"
  validation {
    condition     = var.commit == "local" || can(regex("^[0-9a-f]{40}$", var.commit))
    error_message = "commit must be a 40-character Git SHA, or 'local'."
  }
}

variable "expiry" {
  description = "Optional expiry date (YYYY-MM-DD) for temporary resources. Plans fail once it has passed."
  type        = string
  default     = null
  validation {
    condition     = var.expiry == null || can(regex("^[0-9]{4}-[0-9]{2}-[0-9]{2}$", var.expiry))
    error_message = "expiry must be a YYYY-MM-DD date."
  }
}
