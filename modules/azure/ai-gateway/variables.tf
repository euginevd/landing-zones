variable "code" {
  description = "Home region code, such as syd."
  type        = string
}

variable "location" {
  description = "Home region for the gateway and network."
  type        = string
}

variable "model_locations" {
  description = "Regions that host model deployments, by code. Australia only for customer data."
  type        = map(string)
  default     = { syd = "australiaeast", mel = "australiasoutheast" }
  validation {
    condition     = alltrue([for l in values(var.model_locations) : contains(["australiaeast", "australiasoutheast"], l)])
    error_message = "Model deployments stay in Australia East or Southeast."
  }
}

variable "tenant_id" {
  description = "Entra tenant that issues callers' tokens."
  type        = string
}

variable "vnet_prefix" {
  description = "AI platform VNet range, from the IP plan."
  type        = string
}

variable "dns_servers" {
  description = "Regional DNS resolver inbound IPs."
  type        = list(string)
}

variable "private_dns_zone_ids" {
  description = "Central Private Link zones by name."
  type        = map(string)
}

variable "models" {
  description = "Approved models: deployment name => format, model, version, SKU and capacity (thousands of tokens a minute)."
  type = map(object({
    format   = optional(string, "OpenAI")
    model    = string
    version  = string
    sku      = optional(string, "Standard")
    capacity = number
  }))
  validation {
    condition     = alltrue([for m in values(var.models) : contains(["Standard", "ProvisionedManaged"], m.sku)])
    error_message = "Regional deployments only (Standard or ProvisionedManaged): no Global or DataZone SKUs."
  }
}

variable "teams" {
  description = "Teams allowed through the gateway: Entra client IDs of their agents, approved deployments, token limit a minute, and suspended to stop them (kill switch)."
  type = map(object({
    client_ids        = list(string)
    deployments       = list(string)
    tokens_per_minute = number
    suspended         = optional(bool, false)
  }))
  default = {}
}

variable "content_filter_threshold" {
  description = "Severity at which harm categories are blocked: Low, Medium or High."
  type        = string
  default     = "Medium"
}

variable "publisher_email" {
  description = "API Management publisher contact. Fictional."
  type        = string
  default     = "ai-platform@reef.example.com"
}

variable "log_analytics_workspace_id" {
  description = "Operations workspace for gateway and model logs."
  type        = string
}

variable "tags" {
  description = "Tags."
  type        = map(string)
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

variable "reef_range" {
  description = "Addresses allowed to reach the private endpoints. Spelled out because the VirtualNetwork tag isn't documented to cover networks behind a Virtual WAN hub."
  type        = string
  default     = "10.0.0.0/8"
}
