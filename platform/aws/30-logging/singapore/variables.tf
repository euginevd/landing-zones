variable "home_region" {
  description = "Home region, where state lives."
  type        = string
  default     = "ap-southeast-2"
}

variable "state_bucket" {
  description = "Terraform state bucket, from 00-bootstrap."
  type        = string
  default     = "arcvault-lz-tfstate-syd"
}

variable "commit" {
  description = "Git commit SHA, stamped by the pipeline."
  type        = string
  default     = "local"
}
