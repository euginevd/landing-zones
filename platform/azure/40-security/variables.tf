variable "location" {
  description = "Region for policy assignment identities and ALZ deployments."
  type        = string
  default     = "australiaeast"
}

variable "security_contact" {
  description = "Defender for Cloud security contact. Fictional."
  type        = string
  default     = "soc@arcvault.com.au"
}

variable "allowed_locations" {
  description = "GR-01 allowed regions: Sydney, Melbourne, Singapore."
  type        = list(string)
  default     = ["australiaeast", "australiasoutheast", "southeastasia"]
}

variable "guardrail_stages" {
  description = "Rollout stage per GR: canary-audit (canary, DoNotEnforce), canary (canary, enforced) or live (canary and bank, enforced)."
  type        = map(string)
  default = {
    "GR-01" = "live"
    "GR-02" = "live"
    "GR-03" = "live"
    "GR-04" = "live"
    "GR-06" = "live"
    "GR-07" = "live"
    "GR-08" = "live"
    "GR-10" = "canary"
    "GR-14" = "canary"
  }
  validation {
    condition     = alltrue([for s in values(var.guardrail_stages) : contains(["canary-audit", "canary", "live"], s)])
    error_message = "Stages are canary-audit, canary or live."
  }
}

variable "enable_telemetry" {
  description = "AVM usage telemetry to Microsoft. Off for the bank."
  type        = bool
  default     = false
}

variable "commit" {
  description = "Git commit SHA, stamped by the pipeline."
  type        = string
  default     = "local"
}
