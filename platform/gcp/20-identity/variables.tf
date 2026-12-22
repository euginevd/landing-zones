variable "managed_ad" {
  description = "Managed Microsoft AD. Enable once 50-network has created the hub VPC; the trust secret is loaded by hand first."
  type = object({
    enabled       = bool
    onprem_domain = optional(string, "corp.reef.example.com")
    onprem_dns    = optional(list(string), ["10.0.0.10", "10.16.0.10"])
  })
  default = { enabled = false }
}

variable "break_glass_accounts" {
  description = "Cloud Identity super admins, not federated, created by hand with hardware keys. Fictional."
  type        = list(string)
  default     = ["bg-01@reef.example.com", "bg-02@reef.example.com"]
}

variable "commit" {
  description = "Git commit SHA, stamped by the pipeline."
  type        = string
  default     = "local"
}
