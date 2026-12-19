variable "account_id" {
  description = "The team's account."
  type        = string
}

variable "instance_arn" {
  description = "IAM Identity Center instance ARN (20-identity)."
  type        = string
}

variable "identity_store_id" {
  description = "Identity store ID (20-identity)."
  type        = string
}

variable "assignments" {
  description = "Entra group display name (synced through SCIM) => permission set ARN. Teams get read-only."
  type        = map(string)
}
