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
  description = "IaC adoption a subscription needs before it leaves Transitional (docs/standards/iac.md)."
  type        = number
  default     = 95
}
