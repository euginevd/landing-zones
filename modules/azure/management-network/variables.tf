variable "code" {
  description = "Region code, such as syd."
  type        = string
}

variable "location" {
  description = "Azure region."
  type        = string
}

variable "vnet_prefix" {
  description = "The region's management range from platform-config."
  type        = string
}

variable "reef_range" {
  description = "Addresses allowed to reach the private endpoints. Spelled out because the VirtualNetwork tag isn't documented to cover networks behind a Virtual WAN hub."
  type        = string
  default     = "10.0.0.0/8"
}

variable "dns_servers" {
  description = "The region's DNS Private Resolver address."
  type        = list(string)
}

variable "private_dns_zone_ids" {
  description = "Central Private Link zones: zone name => ID. Needs the blob and vault zones for the targets given."
  type        = map(string)
}

variable "targets" {
  description = "What to reach privately: name => resource ID and subresource (blob or vault)."
  type = map(object({
    id          = string
    subresource = string
  }))
  validation {
    condition     = alltrue([for t in values(var.targets) : contains(["blob", "vault"], t.subresource)])
    error_message = "Targets are blob storage or key vaults."
  }
}

variable "tags" {
  description = "Tags."
  type        = map(string)
}
