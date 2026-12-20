variable "name" {
  description = "Managed identity name, for example id-lz-deploy."
  type        = string
}

variable "resource_group_name" {
  description = "Resource group that holds the identity."
  type        = string
}

variable "location" {
  description = "Azure region for the identity."
  type        = string
}

variable "github_repository" {
  description = "The only repo trusted, as owner/name."
  type        = string
  validation {
    condition     = can(regex("^[A-Za-z0-9-]+/[A-Za-z0-9._-]+$", var.github_repository))
    error_message = "github_repository must be owner/name."
  }
}

variable "subjects" {
  description = "GitHub OIDC subject suffixes after repo:owner/name:, for example pull_request or environment:prod. Entra matches them exactly."
  type        = list(string)
  validation {
    condition     = length(var.subjects) > 0 && length(var.subjects) <= 20 && alltrue([for s in var.subjects : !strcontains(s, "*")])
    error_message = "Give 1 to 20 exact subjects; wildcards aren't allowed."
  }
}

variable "role_assignments" {
  description = "Roles for the identity, keyed by a stable name, each with an optional ABAC condition (version 2.0 by default)."
  type = map(object({
    scope             = string
    role              = string
    condition         = optional(string)
    condition_version = optional(string)
  }))
  default = {}
}

variable "tags" {
  description = "Tags from modules/shared/tags."
  type        = map(string)
  default     = {}
}
