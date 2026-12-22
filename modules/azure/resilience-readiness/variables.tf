variable "name" {
  description = "Workload name, app-env: names the service group."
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

variable "subscription_id" {
  description = "The workload's subscription ID."
  type        = string
}

variable "tenant_id" {
  description = "Entra tenant ID; also the root service group's ID."
  type        = string
}

variable "location" {
  description = "Location for the policy assignment's metadata."
  type        = string
}

variable "tags" {
  description = "Mandatory tags."
  type        = map(string)
  default     = {}
}
