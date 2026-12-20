variable "name" {
  description = "Subscription name from modules/shared/naming: app-env."
  type        = string
}

variable "billing_scope" {
  description = "Billing scope (enrollment or MCA invoice section) for new subscriptions."
  type        = string
}

variable "workload" {
  description = "Production or DevTest offer."
  type        = string
  validation {
    condition     = contains(["Production", "DevTest"], var.workload)
    error_message = "workload is Production or DevTest."
  }
}

variable "management_groups" {
  description = "Management group IDs (names): corp, online and decommissioned."
  type = object({
    corp           = string
    online         = string
    decommissioned = string
  })
}

variable "internet_facing" {
  description = "Approved internet-facing app: Online instead of Corp."
  type        = bool
  default     = false
}

variable "location" {
  description = "Primary region."
  type        = string
}

variable "network" {
  description = "Team VNet: IPAM pool for the environment, prefix length, the regional hub, and DNS servers."
  type = object({
    ipam_pool_id  = string
    prefix_length = number
    hub_id        = string
    dns_servers   = list(string)
  })
}

variable "team_group_object_id" {
  description = "Entra group of the team's people, given Reader only."
  type        = string
}

variable "github" {
  description = "Team repo (owner/name) and the GitHub environments its deploy identity trusts."
  type = object({
    owner        = string
    repository   = string
    environments = list(string)
  })
}

variable "assignable_roles" {
  description = "Role definition GUIDs the team's deploy identity may grant to its own workload identities."
  type        = list(string)
  default = [
    "4633458b-17de-408a-b874-0445c86b69e6", # Key Vault Secrets User
    "e147488a-f6f5-4113-8e2d-b22465e65bf6", # Key Vault Crypto Service Encryption User
    "ba92f5b4-2d11-453d-a403-e96b0029c9fe", # Storage Blob Data Contributor
    "2a2b9908-6ea1-4ae2-8e65-a410df84e7d1", # Storage Blob Data Reader
    "53ca6127-db72-4b80-b1b0-d745d6d5456d", # Azure AI User
    "5e0bd9bd-7b93-4f28-af87-19fc36ad61bd", # Cognitive Services OpenAI User
    "1407120a-92aa-4202-b7e9-c0e197c71c8f", # Search Index Data Reader
    "7f951dda-4ed3-4680-a7ca-43fe172d538d", # AcrPull
  ]
}

variable "budget" {
  description = "Monthly budget in the billing currency, with alert contacts."
  type = object({
    amount   = number
    contacts = list(string)
  })
}

variable "contacts" {
  description = "Team mailboxes for Defender for Cloud security and operations notices, and a phone number. Billing notices go through the budget."
  type = object({
    security   = string
    billing    = string
    operations = string
    phone      = string
  })
  validation {
    condition     = alltrue([for e in [var.contacts.security, var.contacts.billing, var.contacts.operations] : can(regex("^[^@\\s]+@[^@\\s]+\\.[^@\\s]+$", e))])
    error_message = "Each contact must be an email address."
  }
}

variable "soc_contact" {
  description = "SOC mailbox; must match security_contact in platform/azure/40-security."
  type        = string
  default     = "soc@bank.example.com"
}

variable "decommission" {
  description = "Decommission request date (YYYY-MM-DD), or null while the subscription is active."
  type        = string
  default     = null
  validation {
    condition     = var.decommission == null || can(formatdate("YYYY", "${var.decommission}T00:00:00Z"))
    error_message = "decommission is a date such as 2027-03-01."
  }
}

variable "hold_days" {
  description = "Days in Decommissioned before the subscription is cancelled."
  type        = number
  default     = 30
}

variable "tags" {
  description = "Tags from modules/shared/tags, plus backup-tier."
  type        = map(string)
}
