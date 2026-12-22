variable "location" {
  description = "Region for policy assignment identities and ALZ deployments."
  type        = string
  default     = "australiaeast"
}

variable "cspm_extensions" {
  description = "Defender CSPM extensions switched on, matching the built-in policy's defaults."
  type        = list(string)
  default     = ["SensitiveDataDiscovery", "ContainerRegistriesVulnerabilityAssessments", "AgentlessDiscoveryForKubernetes", "AgentlessVmScanning", "EntraPermissionsManagement"]
}

variable "security_contact" {
  description = "Defender for Cloud security contact. Fictional."
  type        = string
  default     = "soc@reef.example.com"
}

variable "allowed_locations" {
  description = "GR-01 allowed regions: Sydney, Melbourne, Singapore."
  type        = list(string)
  default     = ["australiaeast", "australiasoutheast", "southeastasia"]
}

variable "guardrail_stages" {
  description = "Rollout stage per GR: canary-audit (canary, DoNotEnforce), canary (canary, enforced), live-audit (canary enforced, reef in DoNotEnforce) or live (canary and bank, enforced)."
  type        = map(string)
  default = {
    "GR-01" = "live"
    "GR-02" = "live"
    "GR-03" = "live"
    "GR-04" = "live"
    "GR-06" = "live"
    "GR-07" = "live"
    "GR-08" = "live"
    "GR-09" = "live"
    "GR-10" = "live-audit"
    "GR-11" = "live-audit"
    "GR-13" = "live"
    "GR-14" = "live-audit"
  }
  validation {
    condition     = alltrue([for s in values(var.guardrail_stages) : contains(["canary-audit", "canary", "live-audit", "live"], s)])
    error_message = "Stages are canary-audit, canary, live-audit or live."
  }
}

variable "enable_telemetry" {
  description = "AVM usage telemetry to Microsoft. Off for the group."
  type        = bool
  default     = false
}

variable "commit" {
  description = "Git commit SHA, stamped by the pipeline."
  type        = string
  default     = "local"
}

variable "platform_ops_email" {
  description = "Platform operations mailbox for alerts. Fictional."
  type        = string
  default     = "platform-ops@reef.example.com"
}

variable "datadog_principal_id" {
  description = "Object ID of the identity Datadog's Azure integration uses to read Event Hubs. Fictional."
  type        = string
  default     = "00000000-0000-0000-0000-0000000dd001"
}

variable "datadog_tables" {
  description = "Operations workspace tables streamed to Datadog."
  type        = list(string)
  default     = ["AzureActivity", "AzureMetrics", "Heartbeat", "Perf", "Event", "Syslog", "AppTraces", "AppRequests", "ApiManagementGatewayLogs", "ApiManagementGatewayLlmLog", "Update", "UpdateSummary"]
}

variable "patch_rings" {
  description = "Update Manager rings: nonprod first, prod a week later, in Sydney time."
  type = map(object({
    start = string
    recur = string
  }))
  default = {
    ring0 = { start = "2027-01-12 22:00", recur = "Month Second Tuesday" }
    ring1 = { start = "2027-01-19 22:00", recur = "Month Third Tuesday" }
    ring2 = { start = "2027-01-23 22:00", recur = "Month Fourth Saturday" }
  }
}

variable "arc_onboarding_group_id" {
  description = "Entra group allowed to onboard on-premises servers to Arc. Fictional."
  type        = string
  default     = "00000000-0000-0000-0000-0000000a2c01"
}

variable "cost_centre_budgets" {
  description = "Monthly budget in AUD, the billing currency, per cost centre on the cost-centre tag across the group."
  type = map(object({
    monthly  = number
    contacts = list(string)
  }))
  default = {
    "cc-1000" = { monthly = 60000, contacts = ["platform-finops@reef.example.com"] }
    "cc-4521" = { monthly = 15000, contacts = ["cc-4521-owner@reef.example.com"] }
  }
}

variable "venafi_principal_id" {
  description = "Object ID of Venafi's discovery identity. Fictional."
  type        = string
  default     = "00000000-0000-0000-0000-0000000e0001"
}

variable "hsm_admin_object_ids" {
  description = "Entra groups that administer the Managed HSM (key custodians). Fictional."
  type        = list(string)
  default     = ["00000000-0000-0000-0000-0000000c5d01"]
}

variable "hsm_activated" {
  description = "Set true once the security domain ceremony has activated the Managed HSM."
  type        = bool
  default     = false
}

variable "soc_group_id" {
  description = "The forensics group, cld-security (security engineering and SecOps, platform/shared/entra): copies evidence to sec-forensics and alone signs its manifests. Fictional ID."
  type        = string
  default     = "00000000-0000-0000-0000-0000000000b4"
}

variable "subscription_policy_exempt_ids" {
  description = "Object IDs allowed to move subscriptions across the tenant boundary: the vending deploy identity. Fictional."
  type        = list(string)
  default     = ["00000000-0000-0000-0000-0000000a0d01"]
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

variable "enforce_app_code_tag" {
  description = "GR-07 app-code check: the app tag must be a four-letter app code (decision 0060). Off until the platform owner switches it on."
  type        = bool
  default     = false
}

variable "recovery_group_id" {
  description = "Group eligible through PIM to restore into sec-recovery during an incident. Fictional."
  type        = string
  default     = "00000000-0000-0000-0000-0000000c5c02"
}
