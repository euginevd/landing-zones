variable "blueprint_name" {
  description = "Agent identity blueprint display name, one per team app, for example fincrime-aml-agents-prod."
  type        = string
}

variable "agents" {
  description = "Agent names; each gets its own Entra Agent ID from the blueprint."
  type        = set(string)
  validation {
    condition     = alltrue([for a in var.agents : can(regex("^[a-z][a-z0-9-]{1,30}$", a))])
    error_message = "Agent names are lowercase letters, digits and dashes."
  }
}

variable "sponsor_group_ids" {
  description = "Entra group object IDs accountable for the agents (the team's owners group)."
  type        = list(string)
  validation {
    condition     = length(var.sponsor_group_ids) > 0
    error_message = "Every agent needs a sponsor."
  }
}

variable "tenant_id" {
  description = "Entra tenant ID, the issuer for the managed identity credential."
  type        = string
}

variable "runtime_identity_principal_id" {
  description = "Principal ID of the managed identity the agents run as; the blueprint trusts only it. No secrets."
  type        = string
}
