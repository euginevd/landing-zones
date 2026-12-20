variable "app" {
  description = "App code."
  type        = string
}

variable "environment" {
  description = "sbx, dev, test or prod."
  type        = string
}

variable "region" {
  description = "Region folder."
  type        = string
}

variable "subscription_id" {
  description = "The team's subscription, from the subscription part."
  type        = string
}

variable "deploy_client_id" {
  description = "Client ID of the team's deploy identity."
  type        = string
}

variable "tags" {
  description = "Tags from the subscription part."
  type        = map(string)
}

variable "owns_repo" {
  description = "True for the one tenant folder that creates the repo."
  type        = bool
}

variable "team_slug" {
  description = "GitHub team given write access."
  type        = string
}

variable "environments" {
  description = "All of the app's environments, for the repo's workflow."
  type        = list(string)
}

variable "regions" {
  description = "Every region the app runs in, primary first: Sydney, then Melbourne for recovery."
  type        = list(string)
  default     = ["sydney"]
}

variable "template_values" {
  description = "Values for templates/team-repo."
  type        = map(string)
  default     = {}
}

variable "log_analytics_workspace_id" {
  description = "Platform operations workspace, for agent and model logs."
  type        = string
  default     = "/subscriptions/00000000-0000-0000-0000-000000000101/resourceGroups/rg-lz-management-syd/providers/Microsoft.OperationalInsights/workspaces/law-lz-ops-syd"
}
