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

variable "project_id" {
  description = "The team's project, from the project part."
  type        = string
}

variable "deploy_service_account" {
  description = "Email of the team's deploy service account."
  type        = string
}

variable "workload_identity_provider" {
  description = "Full name of the GitHub workload identity provider."
  type        = string
}

variable "labels" {
  description = "Labels from the project part."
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

variable "template_values" {
  description = "Values for templates/team-repo."
  type        = map(string)
  default     = {}
}

variable "regions" {
  description = "Every region the app runs in, primary first: Sydney, then Melbourne for recovery."
  type        = list(string)
  default     = ["sydney"]
}

variable "backup_protected" {
  description = "Instances to enrol in backup: name => instance ID and tier."
  type = map(object({
    instance = string
    tier     = string
  }))
  default = {}
}

variable "agents" {
  description = "Agent container image and the approved models it calls; null for no agents."
  type = object({
    image  = string
    models = list(string)
  })
  default = null
}
