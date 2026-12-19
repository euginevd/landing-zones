variable "project_id" {
  description = "Project that holds the pool and service accounts."
  type        = string
}

variable "pool_id" {
  description = "Workload identity pool ID."
  type        = string
  default     = "github"
}

variable "github_owners" {
  description = "GitHub owners whose tokens the pool accepts."
  type        = list(string)
}

variable "service_accounts" {
  description = "Service account ID => description, repository (owner/name) and exact OIDC subjects it trusts, such as environment:gcp-prod."
  type = map(object({
    description = string
    repository  = string
    subjects    = list(string)
  }))
  validation {
    condition     = alltrue([for v in values(var.service_accounts) : alltrue([for s in v.subjects : !strcontains(s, "*")])])
    error_message = "Subjects must be exact; no wildcards."
  }
  validation {
    condition     = alltrue([for k, v in var.service_accounts : alltrue([for s in v.subjects : s != "pull_request"]) if !endswith(k, "-plan")])
    error_message = "Only a plan service account may trust pull requests."
  }
}
