variable "ops_retention_days" {
  description = "Interactive retention in the operations workspace."
  type        = number
  default     = 90
}

variable "security_retention_days" {
  description = "Interactive retention in the Sentinel workspace; the seven-year copy is in immutable storage."
  type        = number
  default     = 365
}

variable "archive_retention_days" {
  description = "Immutable retention for the log archive: seven years."
  type        = number
  default     = 2557
}

variable "commit" {
  description = "Git commit SHA, stamped by the pipeline."
  type        = string
  default     = "local"
}
