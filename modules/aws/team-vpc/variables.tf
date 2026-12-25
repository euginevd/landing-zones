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
    condition     = floor(var.netmask_length) == var.netmask_length && var.netmask_length >= 18 && var.netmask_length <= 26
    error_message = "The IPAM pools allocate whole prefixes from /18 to /26."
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
    condition     = alltrue([for c in var.route_cidrs : can(cidrnetmask(c)) && try(cidrhost(c, 0) == split("/", c)[0], false)])
    error_message = "Each route must be a valid IPv4 CIDR with no host bits set."
  }
  validation {
    condition     = alltrue([for c in var.route_cidrs : try(tonumber(split("/", c)[1]) > 0, false)])
    error_message = "A default route comes only from approved_egress, never from this list (GR-02)."
  }
  validation {
    # The enterprise and on-premises ranges all sit inside RFC 1918.
    condition = alltrue([for c in var.route_cidrs : try(anytrue([
      for p in ["10.0.0.0/8", "172.16.0.0/12", "192.168.0.0/16"] :
      tonumber(split("/", c)[1]) >= tonumber(split("/", p)[1]) && cidrhost("${split("/", c)[0]}/${split("/", p)[1]}", 0) == split("/", p)[0]
    ]), false)])
    error_message = "Team VPCs route only private (RFC 1918) ranges to the core network."
  }
}

variable "approved_egress" {
  description = "Adds a default route to the core network, so the hub firewall can pass the destinations approved for the app. Still no internet gateway or NAT here."
  type        = bool
  default     = false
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

variable "attached" {
  description = "False detaches the VPC from the core network and the hub's DNS profile (step 2 of decommissioning)."
  type        = bool
  default     = true
}
