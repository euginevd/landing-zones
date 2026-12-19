variable "account_id" {
  description = "The vended account (from the account part)."
  type        = string
}

variable "readonly_group" {
  description = "Entra group given read-only access (from the account part)."
  type        = string
}

variable "state_bucket" {
  description = "Platform state bucket."
  type        = string
  default     = "arcvault-lz-tfstate-syd"
}

variable "home_region" {
  description = "Home region."
  type        = string
  default     = "ap-southeast-2"
}
