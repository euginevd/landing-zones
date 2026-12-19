variable "sentinel_app_id_uri" {
  description = "Audience of the Entra app Sentinel's GCP connector signs in as. Fictional."
  type        = string
  default     = "api://00000000-0000-0000-0000-0000000a5e01"
}

variable "secops_email" {
  description = "SecOps mailbox. Fictional."
  type        = string
  default     = "secops@bank.example.com"
}
