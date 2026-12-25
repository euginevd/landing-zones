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

variable "state_bucket" {
  description = "Platform state bucket."
  type        = string
  default     = "reef-lz-tfstate-syd"
}

variable "home_region" {
  description = "Home region."
  type        = string
  default     = "ap-southeast-2"
}

variable "network" {
  description = "From the request's network block: a private VPC, its internet access (none, or approved for the destinations the request names) and on-premises routes."
  type = object({
    vpc      = optional(bool, false)
    internet = optional(string, "none")
    on_prem  = optional(bool, false)
  })
  default = {}
  validation {
    condition     = contains(["none", "approved"], var.network.internet)
    error_message = "Team VPCs have no open internet access; internet is \"none\" or \"approved\"."
  }
  validation {
    condition     = var.network.vpc || var.network.internet == "none"
    error_message = "An approved route out needs a VPC."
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

variable "ai" {
  description = "Lets the app's roles call approved Claude models through Bedrock in Sydney and Melbourne, and logs every call. Off by default."
  type        = bool
  default     = false
  validation {
    condition     = !var.ai || contains(["sydney", "melbourne"], var.region)
    error_message = "AI in a web app runs in Sydney or Melbourne only."
  }
}

variable "database" {
  description = "Managed database in the app's VPC: none or postgres."
  type        = string
  default     = "none"
  validation {
    condition     = contains(["none", "postgres"], var.database)
    error_message = "database must be none or postgres."
  }
  validation {
    condition     = var.database == "none" || var.network.vpc
    error_message = "A database needs a VPC."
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
