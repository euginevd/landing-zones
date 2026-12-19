variable "guardrail_stages" {
  description = "Stage per GR: canary-audit (Policy Staging, dry-run), canary (Policy Staging, enforced) or live (org or the GR's folder)."
  type        = map(string)
  default = {
    "GR-01" = "live"
    "GR-02" = "live"
    "GR-03" = "live"
    "GR-04" = "live"
    "GR-08" = "live"
    "GR-09" = "live"
    "GR-10" = "canary"
    "GR-11" = "canary"
    "GR-13" = "live"
    "BASE"  = "live"
  }
  validation {
    condition     = alltrue([for s in values(var.guardrail_stages) : contains(["canary-audit", "canary", "live"], s)])
    error_message = "Stages are canary-audit, canary or live."
  }
}

variable "pipeline_group" {
  description = "Group holding every team deploy service account (added at vending), exempt from GR-05."
  type        = string
  default     = "cld-pipelines@arcvault.com.au"
}

variable "secops_email" {
  description = "SecOps mailbox. Fictional."
  type        = string
  default     = "secops@arcvault.com.au"
}
