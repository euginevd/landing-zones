variable "name" {
  description = "Workload account name, app-env."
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

variable "app_code" {
  description = "App code: Resilience Hub finds the workload's resources by their app-code tag."
  type        = string
}

variable "region" {
  description = "AWS region these Config rules run in."
  type        = string
}

variable "regions" {
  description = "Every AWS region the workload runs in, primary first."
  type        = list(string)
}

variable "register" {
  description = "True in the primary region folder: registers the workload with Resilience Hub once per account."
  type        = bool
  default     = true
}

variable "tags" {
  description = "Mandatory tags."
  type        = map(string)
  default     = {}
}
