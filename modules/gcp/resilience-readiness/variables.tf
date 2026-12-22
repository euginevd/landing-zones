variable "project_id" {
  description = "The workload's project, which holds its Backup and DR vault."
  type        = string
}

variable "name" {
  description = "Workload name, app-env."
  type        = string
}

variable "tier" {
  description = "Backup tier: tier-critical, tier-important or tier-standard. Only critical and important are checked."
  type        = string
  validation {
    condition     = contains(["tier-critical", "tier-important", "tier-standard"], var.tier)
    error_message = "tier must be tier-critical, tier-important or tier-standard."
  }
}

variable "notification_channels" {
  description = "Cloud Monitoring channels in this project that get the alert. Empty: incidents show only in the project's Cloud Monitoring."
  type        = list(string)
  default     = []
}

variable "labels" {
  description = "Mandatory labels."
  type        = map(string)
  default     = {}
}
