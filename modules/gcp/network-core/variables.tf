variable "org_id" {
  description = "Organisation ID."
  type        = string
}

variable "projects" {
  description = "Project IDs: network (hub) and the Shared VPC hosts prod, nonprod and dev."
  type = object({
    network = string
    prod    = string
    nonprod = string
    dev     = string
  })
}

variable "regions" {
  description = "Region folder => location and ranges (from platform-config networks)."
  type = map(object({
    location = string
    ranges   = map(string)
  }))
}

variable "sandbox_folder" {
  description = "Sandbox folder (folders/<id>): no route to the corporate network."
  type        = string
}

variable "dns_forwarders" {
  description = "Domain => DNS servers: on-premises, and the AWS and Azure inbound resolvers."
  type        = map(list(string))
}

variable "internal_zone" {
  description = "GCP's subdomain of the internal namespace."
  type        = string
  default     = "gcp.bank.internal"
}

variable "firewall" {
  description = "Inspection: ngfw (Cloud NGFW Enterprise) or paloalto (VM-Series through Network Security Integration)."
  type = object({
    type                     = string
    intercept_endpoint_group = optional(string)
  })
  default = { type = "ngfw" }
  validation {
    condition     = contains(["ngfw", "paloalto"], var.firewall.type) && (var.firewall.type == "ngfw" || var.firewall.intercept_endpoint_group != null)
    error_message = "firewall.type is ngfw, or paloalto with the intercept endpoint group from the Panorama-managed deployment."
  }
}

variable "labels" {
  description = "Labels."
  type        = map(string)
}
