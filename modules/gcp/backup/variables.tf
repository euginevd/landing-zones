variable "project_id" {
  description = "Project that holds the vault and plans."
  type        = string
}

variable "name" {
  description = "Name prefix."
  type        = string
}

variable "location" {
  description = "Region of the protected resources (plans live here)."
  type        = string
  default     = "australia-southeast1"
}

variable "vault_location" {
  description = "Where backups are kept: Melbourne, so they restore there."
  type        = string
  default     = "australia-southeast2"
}

variable "tiers" {
  description = "Tiers from policies/backup/tiers.yaml."
  type = map(object({
    frequency              = string
    local_retention_days   = number
    central_copy           = string
    central_retention_days = number
  }))
}

variable "protected" {
  description = "Resources labelled backup-tier: name => Compute Engine instance ID (projects/<p>/zones/<z>/instances/<n>) and tier."
  type = map(object({
    instance = string
    tier     = string
  }))
  default = {}
  validation {
    condition     = alltrue([for r in values(var.protected) : startswith(r.tier, "tier-")])
    error_message = "Tier comes from the backup-tier label: tier-critical, tier-important or tier-standard."
  }
}

variable "enforced_from" {
  description = "When the vault's minimum retention locks (RFC 3339). After this it can only be raised."
  type        = string
  default     = "2027-01-01T00:00:00Z"
}

variable "labels" {
  description = "Labels."
  type        = map(string)
}
