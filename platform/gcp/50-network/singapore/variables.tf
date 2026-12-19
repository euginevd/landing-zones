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
    "corp.bank.example.com" = ["10.0.0.10", "10.16.0.10"]
    "aws.bank.internal"     = ["10.68.0.10", "10.76.0.10"]
    "azure.bank.internal"   = ["10.100.2.4", "10.108.2.4"]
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

variable "ai_teams" {
  description = "Teams given models through the AI gateway, added by request (Sydney only)."
  type = map(object({
    models            = list(string)
    tokens_per_minute = number
  }))
  validation {
    condition     = alltrue(flatten([for t in values(var.ai_teams) : [for m in t.models : contains(local.approved_models, m)]]))
    error_message = "Teams can only be given models on the GR-13 approved list."
  }
  default = {
    fincrime-aml-agents = { models = ["publishers/google/models/gemini-2.5-pro", "publishers/google/models/text-embedding-005"], tokens_per_minute = 400000 }
  }
}

variable "ai_proxy_bundle" {
  description = "Zipped modules/gcp/ai-gateway/apiproxy, built by the pipeline."
  type        = string
  default     = null
}
