variable "name" {
  description = "Repo name: the app code."
  type        = string
}

variable "create" {
  description = "True for the one tenant folder that owns the repo; the others only add their environment."
  type        = bool
}

variable "template_values" {
  description = "Values for the .tftpl files in templates/team-repo."
  type        = map(string)
  default     = {}
}

variable "team_slug" {
  description = "GitHub team given write access (synced from the team's Entra group)."
  type        = string
}

variable "environment" {
  description = "GitHub environment for this tenant folder: sbx, dev, test or prod."
  type        = string
}

variable "prod_reviewer_team_ids" {
  description = "Teams that must approve prod deployments."
  type        = list(number)
  default     = []
}

variable "variables" {
  description = "Actions variables for this environment, such as AWS_DEPLOY_ROLE_ARN and AWS_REGION."
  type        = map(string)
}

variable "template_dir" {
  description = "Path to the starter files."
  type        = string
  default     = null
}

variable "cloud" {
  description = "Cloud whose infra starter and deploy workflow the repo gets: aws, azure or gcp."
  type        = string
  default     = "aws"
  validation {
    condition     = contains(["aws", "azure", "gcp"], var.cloud)
    error_message = "cloud is aws, azure or gcp."
  }
}
