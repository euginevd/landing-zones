variable "firewall" {
  description = "Inspection: ngfw (Cloud NGFW Enterprise, default) or paloalto with the Panorama-managed intercept endpoint group."
  type = object({
    type                     = string
    intercept_endpoint_group = optional(string)
  })
  default = { type = "ngfw" }
}

variable "dns_forwarders" {
  description = "Domain => DNS servers: on-premises, and the AWS and Azure inbound resolvers."
  type        = map(list(string))
  default = {
    "corp.arcvault.com.au" = ["10.0.0.10", "10.16.0.10"]
    "aws.bank.internal"    = ["10.68.0.10", "10.76.0.10"]
    "azure.bank.internal"  = ["10.100.2.4", "10.108.2.4"]
  }
}

variable "public_apps" {
  description = "Apps published through the central load balancer (Sydney only), added by request."
  type = map(object({
    hostnames          = list(string)
    region             = string
    service_attachment = string
  }))
  default = {}
}

variable "commit" {
  description = "Git commit SHA, stamped by the pipeline."
  type        = string
  default     = "local"
}
