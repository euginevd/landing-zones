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

variable "setup_ips" {
  description = "Public IPv4 addresses allowed in for the first build only, before the private endpoints exist. Empty means private only."
  type        = list(string)
  default     = []
  validation {
    condition     = alltrue([for ip in var.setup_ips : can(regex("^[0-9]{1,3}(\\.[0-9]{1,3}){3}$", ip))])
    error_message = "List single addresses, not ranges."
  }
}
