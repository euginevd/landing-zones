variable "essential_contacts" {
  description = "Who Google notifies, by category. Fictional."
  type        = map(list(string))
  default = {
    "platform-ops@reef.example.com"    = ["TECHNICAL", "PRODUCT_UPDATES", "SUSPENSION"]
    "secops@reef.example.com"          = ["SECURITY"]
    "platform-finops@reef.example.com" = ["BILLING"]
    "legal@reef.example.com"           = ["LEGAL"]
  }
}

variable "commit" {
  description = "Git commit SHA, stamped by the pipeline."
  type        = string
  default     = "local"
}
