variable "org_id" {
  description = "Organisation ID, for the detective check."
  type        = string
}

variable "project_id" {
  description = "infra-network, which holds the central load balancer."
  type        = string
}

variable "apps" {
  description = "Public apps: name => hostnames and the team's Private Service Connect service attachment (region and URI)."
  type = map(object({
    hostnames          = list(string)
    region             = string
    service_attachment = string
  }))
  default = {}
}

variable "labels" {
  description = "Labels."
  type        = map(string)
}

variable "hub_network" {
  description = "Hub VPC ID, where the PSC NEGs sit."
  type        = string
}

variable "hub_subnets" {
  description = "GCP region => hub subnet ID."
  type        = map(string)
}
