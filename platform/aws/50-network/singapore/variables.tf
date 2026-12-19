variable "home_region" {
  description = "Home region, where state lives."
  type        = string
  default     = "ap-southeast-2"
}

variable "state_bucket" {
  description = "State bucket from 00-bootstrap."
  type        = string
  default     = "arcvault-lz-tfstate-syd"
}

variable "commit" {
  description = "Git commit SHA, set by the pipeline."
  type        = string
  default     = "local"
}

variable "firewall_vendor" {
  description = "Inspection firewall: native (AWS Network Firewall) or paloalto (Cloud NGFW)."
  type        = string
  default     = "native"
}

variable "ngfw_endpoint_service_name" {
  description = "Cloud NGFW endpoint service for this region, when firewall_vendor is paloalto."
  type        = string
  default     = null
}

variable "dns_forwarders" {
  description = "Domain => DNS servers: on-premises, and the Azure and GCP inbound resolvers."
  type        = map(list(string))
  default = {
    "corp.arcvault.com.au"  = ["10.0.0.10", "10.16.0.10"]
    "azure.arcvault.com.au" = ["10.100.0.4", "10.104.0.4"]
    "gcp.arcvault.com.au"   = ["10.132.0.2", "10.140.0.2"]
  }
}
