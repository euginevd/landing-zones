variable "guardrail_stages" {
  description = "Stage per GR: canary-audit (Policy Staging, dry-run), canary (Policy Staging, enforced), live-audit (canary plus a dry run at the org or the GR's folder) or live (enforced there)."
  type        = map(string)
  default = {
    "GR-01" = "live"
    "GR-02" = "live"
    "GR-03" = "live"
    "GR-04" = "live"
    "GR-08" = "live"
    "GR-09" = "live"
    "GR-10" = "live-audit"
    "GR-11" = "live-audit"
    "GR-13" = "live"
    "BASE"  = "live"
  }
  validation {
    condition     = alltrue([for s in values(var.guardrail_stages) : contains(["canary-audit", "canary", "live-audit", "live"], s)])
    error_message = "Stages are canary-audit, canary, live-audit or live."
  }
}

variable "pipeline_group" {
  description = "Group holding every team deploy service account (added at vending), exempt from GR-05."
  type        = string
  default     = "cld-pipelines@reef.example.com"
}

variable "secops_email" {
  description = "SecOps mailbox. Fictional."
  type        = string
  default     = "secops@reef.example.com"
}

variable "platform_email" {
  description = "Platform team mailbox for alerts and budgets. Fictional."
  type        = string
  default     = "cloud-platform@reef.example.com"
}

variable "datadog_principal" {
  description = "Datadog's service account that impersonates sa-datadog, from the Datadog GCP integration page. Fictional."
  type        = string
  default     = "ddgci-0000000000000000@datadog-gci-sts-au1-prod.iam.gserviceaccount.com"
}

variable "venafi_principal" {
  description = "Venafi's federated identity allowed to act as sa-venafi. Fictional."
  type        = string
  default     = "principalSet://iam.googleapis.com/projects/100000000101/locations/global/workloadIdentityPools/venafi/*"
}

variable "cost_centre_budgets" {
  description = "Monthly AUD budget per cost centre label."
  type        = map(number)
  default     = { cc-1000 = 150000, cc-4521 = 40000, cc-4610 = 25000 }
}

variable "thales_endpoints" {
  description = "Thales CipherTrust Manager EKM addresses on-premises, reached over the interconnect. Fictional."
  type        = map(string)
  default     = { syd-dc1 = "10.10.20.10", mel-dc2 = "10.20.20.10" }
}

variable "thales_server_certificate" {
  description = "DER (base64) of the CipherTrust EKM server certificate. Placeholder until the key ceremony."
  type        = string
  default     = "MIIBplaceholder"
}

variable "secops_group" {
  description = "The forensics group, cld-security (security engineering and SecOps, the same group as in 20-identity): copies evidence to sec-forensics and alone signs its manifests. Fictional."
  type        = string
  default     = "cld-security@reef.example.com"
}

variable "enforce_app_code_tag" {
  description = "GR-07 app-code check: the app tag must be a four-letter app code (decision 0060). Off until the platform owner switches it on."
  type        = bool
  default     = false
}

variable "recovery_group" {
  description = "Group eligible through PAM to restore into and work in sec-recovery during an incident."
  type        = string
  default     = "cld-recovery@reef.example.com"
}

variable "backup_admin_group" {
  description = "The only people who can restore from, change or remove backups in the central vault."
  type        = string
  default     = "cld-backup-admins@reef.example.com"
}
