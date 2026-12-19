output "repository" {
  description = "Repo name."
  value       = local.repo
}

output "files" {
  description = "Starter files written to the repo."
  value       = keys(local.files)
}

output "environment" {
  description = "GitHub environment this folder wired up."
  value       = github_repository_environment.this.environment
}

output "variables" {
  description = "Actions variable names set on the environment."
  value       = keys(github_actions_environment_variable.this)
}
