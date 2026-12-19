variable "home_region" {
  description = "Home region, where state lives."
  type        = string
  default     = "ap-southeast-2"
}

variable "state_bucket" {
  description = "State bucket from 00-bootstrap."
  type        = string
  default     = "arcvault-lz-tfstate-syd"
}

variable "commit" {
  description = "Git commit SHA, set by the pipeline."
  type        = string
  default     = "local"
}

variable "migrations_dir" {
  description = "Folder of migration wave files."
  type        = string
  default     = "../../../requests/migrations"
}

variable "exceptions_dir" {
  description = "Exception register."
  type        = string
  default     = "../../../policies/exceptions"
}

variable "min_iac_adoption_pct" {
  description = "IaC adoption an account needs before it leaves Transitional (docs/standards/iac.md)."
  type        = number
  default     = 95
}
