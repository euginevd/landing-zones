variable "essential_contacts" {
  description = "Who Google notifies, by category. Fictional."
  type        = map(list(string))
  default = {
    "platform-ops@arcvault.com.au"    = ["TECHNICAL", "PRODUCT_UPDATES", "SUSPENSION"]
    "secops@arcvault.com.au"          = ["SECURITY"]
    "platform-finops@arcvault.com.au" = ["BILLING"]
    "legal@arcvault.com.au"           = ["LEGAL"]
  }
}

variable "commit" {
  description = "Git commit SHA, stamped by the pipeline."
  type        = string
  default     = "local"
}
