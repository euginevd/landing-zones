variable "name" {
  description = "Account name, app-env."
  type        = string
}

variable "github_repository" {
  description = "The team's repo, owner/name: the only repo the deploy role trusts."
  type        = string
}

variable "environment" {
  description = "Environment code (sbx, dev, test, prod); the deploy role trusts only this GitHub environment."
  type        = string
}

variable "regions" {
  description = "Regions the account uses: the KMS key is multi-Region with a replica in each extra one."
  type        = list(string)
}

variable "deploy_policy_arns" {
  description = "Managed policies for the deploy role; the blueprint narrows this per workload."
  type        = list(string)
  default     = ["arn:aws:iam::aws:policy/PowerUserAccess"]
}

variable "retired" {
  description = "True strips the pipeline roles of their policies, so the team's repo can no longer change the account."
  type        = bool
  default     = false
}
