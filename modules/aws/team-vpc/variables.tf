variable "name" {
  description = "VPC name, app-env-region-vpc."
  type        = string
}

variable "region" {
  description = "AWS region."
  type        = string
}

variable "segment" {
  description = "Cloud WAN segment the VPC joins, and the IPAM pool's required tag value: prod or nonprod."
  type        = string
  validation {
    condition     = contains(["prod", "nonprod"], var.segment)
    error_message = "Team VPCs join the prod or nonprod segment."
  }
}

variable "ipam_pool_id" {
  description = "IPAM pool for the region and segment."
  type        = string
}

variable "netmask_length" {
  description = "VPC size. The pools allow /18 to /26."
  type        = number
  default     = 22
  validation {
    condition     = var.netmask_length >= 18 && var.netmask_length <= 26
    error_message = "The IPAM pools allocate /18 to /26."
  }
}

variable "az_count" {
  description = "Availability zones: three for critical workloads, two for the rest."
  type        = number
  default     = 2
  validation {
    condition     = contains([2, 3], var.az_count)
    error_message = "A team VPC spans two or three availability zones."
  }
}

variable "core_network_id" {
  description = "Cloud WAN core network ID."
  type        = string
}

variable "core_network_arn" {
  description = "Cloud WAN core network ARN, for routes."
  type        = string
}

variable "route_cidrs" {
  description = "Private ranges to route to the core network."
  type        = list(string)
  validation {
    condition     = !contains(var.route_cidrs, "0.0.0.0/0")
    error_message = "A team VPC has no default route (GR-02)."
  }
}

variable "dns_profile_id" {
  description = "The region's shared Route 53 Profile."
  type        = string
}

variable "flow_log_bucket_arn" {
  description = "Log Archive bucket for VPC flow logs in this region."
  type        = string
}

variable "tags" {
  description = "Mandatory tags."
  type        = map(string)
}
