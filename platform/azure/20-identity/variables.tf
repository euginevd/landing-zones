variable "initial_domain" {
  description = "Tenant's onmicrosoft.com domain, for cloud-only break-glass accounts. Fictional."
  type        = string
  default     = "bankexample.onmicrosoft.com"
}

variable "domain_services" {
  description = "Entra Domain Services for servers that must join a domain, with a forest trust to on-premises AD."
  type = object({
    enabled        = bool
    domain_name    = string
    onprem_fqdn    = string
    onprem_dns_ips = list(string)
    trust_vault_id = string
    trust_secret   = string
  })
  default = {
    enabled        = true
    domain_name    = "aadds.bank.example.com"
    onprem_fqdn    = "corp.bank.example.com"
    onprem_dns_ips = ["10.0.0.10", "10.16.0.10"]
    trust_vault_id = "/subscriptions/00000000-0000-0000-0000-000000000103/resourceGroups/rg-lz-identity-syd/providers/Microsoft.KeyVault/vaults/kv-lz-identity-syd"
    trust_secret   = "aadds-trust"
  }
}

variable "ca_state" {
  description = "Conditional access state. Report-only first, then enabled once sign-in logs are clean."
  type        = string
  default     = "enabled"
  validation {
    condition     = contains(["enabled", "enabledForReportingButNotEnforced"], var.ca_state)
    error_message = "ca_state must be enabled or enabledForReportingButNotEnforced."
  }
}

variable "commit" {
  description = "Git commit SHA, stamped by the pipeline."
  type        = string
  default     = "local"
}
