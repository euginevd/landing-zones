variable "bucket_name" {
  description = "Name of the S3 bucket that holds Terraform state."
  type        = string
}

variable "admin_role_arns" {
  description = "Roles allowed to administer the state key (the deploy role and break-glass)."
  type        = list(string)
}

variable "state_reader_role_arns" {
  description = "Roles that may read and lock state (the plan and deploy roles)."
  type        = list(string)
}

variable "noncurrent_version_days" {
  description = "Days to keep old versions of state files."
  type        = number
  default     = 365
}
