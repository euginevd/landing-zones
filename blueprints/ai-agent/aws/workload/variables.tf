variable "account_name" {
  description = "Account name, team-app-env."
  type        = string
}

variable "repo" {
  description = "Team repo name, team-app."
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
