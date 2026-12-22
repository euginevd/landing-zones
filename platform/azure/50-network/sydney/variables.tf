variable "firewall" {
  description = "Hub firewall: azure (default) or paloalto with the Key Vault secret ID of the Panorama registration string."
  type = object({
    type                      = string
    panorama_config_secret_id = optional(string)
    allowed_fqdns             = optional(list(string), [])
  })
  default = { type = "azure" }
}

variable "dns_forwarders" {
  description = "Domain => DNS servers: on-premises, and the AWS and GCP inbound resolvers."
  type        = map(list(string))
  default = {
    "corp.reef.example.com" = ["10.0.0.10", "10.16.0.10"]
    "aws.reef.internal"     = ["10.68.0.10", "10.76.0.10"]
    "gcp.reef.internal"     = ["10.132.0.2", "10.140.0.2"]
  }
}

variable "commit" {
  description = "Git commit SHA, stamped by the pipeline."
  type        = string
  default     = "local"
}

variable "setup_ips" {
  description = "Public IPv4 addresses allowed in for the first build only, before the private endpoints exist. Empty means private only."
  type        = list(string)
  default     = []
  validation {
    condition     = alltrue([for ip in var.setup_ips : can(regex("^[0-9]{1,3}(\\.[0-9]{1,3}){3}$", ip))])
    error_message = "List single addresses, not ranges."
  }
}
