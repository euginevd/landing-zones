variable "essential_contacts" {
  description = "Who Google notifies, by category. Fictional."
  type        = map(list(string))
  default = {
    "platform-ops@bank.example.com"    = ["TECHNICAL", "PRODUCT_UPDATES", "SUSPENSION"]
    "secops@bank.example.com"          = ["SECURITY"]
    "platform-finops@bank.example.com" = ["BILLING"]
    "legal@bank.example.com"           = ["LEGAL"]
  }
}

variable "commit" {
  description = "Git commit SHA, stamped by the pipeline."
  type        = string
  default     = "local"
}
