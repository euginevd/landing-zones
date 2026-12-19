variable "business_unit" {
  description = "Optional business unit code, up to 8 characters, prefixed to every name. Null for app-env names."
  type        = string
  default     = null
  validation {
    condition     = var.business_unit == null || can(regex("^[a-z][a-z0-9]{1,7}$", var.business_unit))
    error_message = "business_unit must be 2 to 8 lowercase letters or digits."
  }
}

variable "app" {
  description = "App code from the CMDB: exactly four lowercase letters, for example amla."
  type        = string
  validation {
    condition     = can(regex("^[a-z]{4}$", var.app))
    error_message = "app must be exactly four lowercase letters."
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

variable "region" {
  description = "Region folder name: sydney, melbourne or singapore. Optional for account-level names."
  type        = string
  default     = null
  validation {
    condition     = var.region == null || contains(["sydney", "melbourne", "singapore"], var.region)
    error_message = "region must be sydney, melbourne or singapore."
  }
}

variable "max_length" {
  description = "Cloud name length limit for the account or project name, for example 30 for GCP project IDs."
  type        = number
  default     = 64
}
