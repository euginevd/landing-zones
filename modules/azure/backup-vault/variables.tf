variable "name" {
  description = "Name stem, for example lz-central-syd or amla-prod-syd."
  type        = string
}

variable "resource_group_name" {
  description = "Resource group for the vaults."
  type        = string
}

variable "location" {
  description = "Vault region; restores also work in the paired region."
  type        = string
}

variable "tiers" {
  description = "Backup tiers from policies/backup/tiers.yaml."
  type = map(object({
    frequency              = string
    local_retention_days   = number
    central_copy           = string
    central_retention_days = number
  }))
}

variable "central" {
  description = "Central vault: keeps the long central retention instead of the local one."
  type        = bool
  default     = false
}

variable "tags" {
  description = "Tags from modules/shared/tags."
  type        = map(string)
  default     = {}
}

variable "subscription_id" {
  description = "Subscription to assign the tag-based backup policies in. Null to skip (the central vault)."
  type        = string
  default     = null
}

variable "resource_guard_id" {
  description = "Resource Guard in another subscription; its approvers must agree before soft delete, immutability or retention is weakened. Null for none."
  type        = string
  default     = null
  validation {
    condition     = var.resource_guard_id == null || can(regex("^/subscriptions/[0-9a-f-]{36}/resourceGroups/[^/]+/providers/Microsoft.DataProtection/resourceGuards/[^/]+$", var.resource_guard_id))
    error_message = "resource_guard_id must be a Microsoft.DataProtection/resourceGuards resource ID."
  }
}
