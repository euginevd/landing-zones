variable "account_name" {
  description = "Account name, app-env."
  type        = string
}

variable "repo" {
  description = "Team repo name: the app code."
  type        = string
}

variable "github_owner" {
  description = "GitHub organisation that holds team repos."
  type        = string
}

variable "environment" {
  description = "Environment code."
  type        = string
}

variable "region" {
  description = "Region folder this tenant folder is for: sydney, melbourne or singapore."
  type        = string
}

variable "regions" {
  description = "All region folders for this environment, primary first."
  type        = list(string)
}

variable "account_level" {
  description = "True in the primary region folder: it baselines the account and wires up the repo."
  type        = bool
}

variable "owns_repo" {
  description = "True in the one folder that creates the team repo."
  type        = bool
  default     = false
}

variable "first_environment" {
  description = "Environment the repo's pull request plans run against."
  type        = string
  default     = "dev"
}

variable "environments" {
  description = "All the team's environments, in deploy order."
  type        = list(string)
}

variable "tags" {
  description = "Mandatory tags (from the account part), plus backup."
  type        = map(string)
}

variable "backup_tier" {
  description = "Backup tier for the team's resources."
  type        = string
}

variable "team_slug" {
  description = "GitHub team for the app's engineers."
  type        = string
}

variable "prod_reviewer_team_ids" {
  description = "GitHub teams that approve prod deployments."
  type        = list(number)
  default     = []
}

variable "template_values" {
  description = "Values for the repo's README template."
  type        = map(string)
  default     = {}
}

variable "model_profile" {
  description = "Approved cross-region (Australia) inference profile the app's own profile copies from."
  type        = string
  default     = "au.anthropic.claude-sonnet-5-5-v1:0"
}

variable "gateway_policy_mode" {
  description = "How the gateway's policy engine acts on a denied tool call: LOG_ONLY records it, ENFORCE refuses it. Null means ENFORCE in prod and LOG_ONLY elsewhere."
  type        = string
  default     = null
  validation {
    condition     = var.gateway_policy_mode == null || contains(["LOG_ONLY", "ENFORCE"], coalesce(var.gateway_policy_mode, "x"))
    error_message = "gateway_policy_mode is LOG_ONLY or ENFORCE."
  }
}

variable "trace_index_percent" {
  description = "Share of spans Transaction Search indexes as trace summaries. 1% is free; all spans are kept regardless."
  type        = number
  default     = 1
  validation {
    condition     = var.trace_index_percent >= 0 && var.trace_index_percent <= 100
    error_message = "trace_index_percent is between 0 and 100."
  }
}

variable "state_bucket" {
  description = "Platform state bucket."
  type        = string
  default     = "bank-lz-tfstate-syd"
}

variable "home_region" {
  description = "Home region."
  type        = string
  default     = "ap-southeast-2"
}

variable "network" {
  description = "From the request's network block: a private VPC, its internet access (none for now) and on-premises routes."
  type = object({
    vpc      = optional(bool, false)
    internet = optional(string, "none")
    on_prem  = optional(bool, false)
  })
  default = {}
  validation {
    condition     = var.network.internet == "none"
    error_message = "Team VPCs have no internet access; only \"none\" is supported."
  }
  validation {
    condition     = var.network.vpc || !var.network.on_prem
    error_message = "On-premises connectivity needs a VPC."
  }
  validation {
    condition     = !(var.network.vpc && var.environment == "sbx")
    error_message = "Sandbox has no Cloud WAN segment, so it can't have a vended VPC."
  }
}

variable "decommission" {
  description = "Date decommissioning starts, or null."
  type        = string
  default     = null
}

variable "hold_days" {
  description = "Days before a decommissioned account closes; the VPC goes then too."
  type        = number
  default     = 30
}
