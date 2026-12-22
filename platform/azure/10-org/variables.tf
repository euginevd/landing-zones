variable "location" {
  description = "Region for ALZ metadata and deployments."
  type        = string
  default     = "australiaeast"
}

variable "enable_telemetry" {
  description = "AVM usage telemetry to Microsoft. Off for the group."
  type        = bool
  default     = false
}
