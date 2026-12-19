variable "github_repository" {
  description = "The only repo trusted, as owner/name."
  type        = string
  validation {
    condition     = can(regex("^[A-Za-z0-9-]+/[A-Za-z0-9._-]+$", var.github_repository))
    error_message = "github_repository must be owner/name."
  }
}

variable "name_prefix" {
  description = "Prefix for the role names, for example lz or amla-prod."
  type        = string
}

variable "create_oidc_provider" {
  description = "Create the GitHub OIDC provider in this account. False if it already exists."
  type        = bool
  default     = true
}

variable "oidc_provider_arn" {
  description = "Existing GitHub OIDC provider ARN, when create_oidc_provider is false."
  type        = string
  default     = null
}

variable "deploy_subjects" {
  description = "OIDC subjects allowed to assume the deploy role. Defaults to the main branch and the prod and dev environments."
  type        = list(string)
  default     = null
  validation {
    condition     = var.deploy_subjects == null || alltrue([for s in coalesce(var.deploy_subjects, []) : !strcontains(s, "*") && !strcontains(s, ":pull_request")])
    error_message = "Deploy subjects must be exact, with no wildcards and no pull_request subject: pull requests never deploy."
  }
}

variable "deploy_policy_arns" {
  description = "Managed policies attached to the deploy role."
  type        = list(string)
  default     = ["arn:aws:iam::aws:policy/AdministratorAccess"]
}

variable "plan_policy_arns" {
  description = "Managed policies attached to the read-only plan role."
  type        = list(string)
  default     = ["arn:aws:iam::aws:policy/ReadOnlyAccess"]
}

variable "state_bucket_arn" {
  description = "State bucket the plan role may read and lock. Null to skip."
  type        = string
  default     = null
}

variable "max_session_duration" {
  description = "Maximum session length for both roles, in seconds."
  type        = number
  default     = 3600
}

variable "deploy_role_tags" {
  description = "Tags on the deploy role. lz-role-prefix sets the only role names it may create (lz-scp-pipeline-only, GR-05)."
  type        = map(string)
  default     = {}
}
