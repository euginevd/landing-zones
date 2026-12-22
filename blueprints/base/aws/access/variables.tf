variable "account_id" {
  description = "The vended account (from the account part)."
  type        = string
}

variable "readonly_group" {
  description = "Entra group given read-only access (from the account part)."
  type        = string
}

variable "decommission" {
  description = "True removes the team's access (step 2 of decommissioning)."
  type        = bool
  default     = false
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
