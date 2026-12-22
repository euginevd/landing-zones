variable "role_name" {
  description = "Name of the break-glass role deployed in every member account."
  type        = string
  default     = "lz-break-glass"
}

variable "user_names" {
  description = "The two emergency IAM users in the management account. Passwords and FIDO2 keys are set by hand and kept in the break-glass safes (docs/runbooks/break-glass.md)."
  type        = list(string)
  default     = ["breakglass-1", "breakglass-2"]
  validation {
    condition     = length(var.user_names) == 2
    error_message = "Exactly two break-glass users per cloud."
  }
}

variable "target_ou_ids" {
  description = "OUs the break-glass role is deployed to (normally the root)."
  type        = list(string)
}

variable "regions" {
  description = "Regions the alarm rule is deployed to in each account."
  type        = list(string)
}

variable "security_account_id" {
  description = "Account that receives break-glass events (sec-security-tooling)."
  type        = string
}

variable "alert_email" {
  description = "Security team address for break-glass alarms."
  type        = string
}

variable "max_session_seconds" {
  description = "Break-glass session length."
  type        = number
  default     = 3600
}
