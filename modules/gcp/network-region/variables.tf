variable "region" {
  description = "Region folder name."
  type        = string
}

variable "location" {
  description = "GCP region."
  type        = string
}

variable "code" {
  description = "Region code."
  type        = string
}

variable "org_id" {
  description = "Organisation ID, parent of the firewall endpoints."
  type        = string
}

variable "networks" {
  description = "VPCs from network-core: key => id, self_link, project."
  type = map(object({
    id        = string
    self_link = string
    project   = string
  }))
}

variable "ranges" {
  description = "This region's ranges from platform-config."
  type        = map(string)
}

variable "hub_id" {
  description = "NCC hub, for the hybrid spokes."
  type        = string
}

variable "firewall" {
  description = "ngfw (zonal Cloud NGFW endpoints) or paloalto (intercept endpoint group)."
  type = object({
    type                     = string
    intercept_endpoint_group = optional(string)
  })
  default = { type = "ngfw" }
}

variable "zones" {
  description = "Zones for firewall endpoints."
  type        = list(string)
  default     = ["a", "b", "c"]
}

variable "asn" {
  description = "Cloud Router ASN for GCP."
  type        = number
  default     = 65520
}

variable "interconnect" {
  description = "Dedicated Interconnect pair with MACsec, or null where the region has none."
  type = object({
    location    = string
    link_type   = optional(string, "LINK_TYPE_ETHERNET_10G_LR")
    links       = optional(number, 1)
    vlan_ids    = list(number)
    bandwidth   = optional(string, "BPS_5G")
    noc_contact = optional(string, "network-ops@arcvault.com.au")
  })
  default = null
}

variable "vpn_sites" {
  description = "HA VPN peers: on-premises backup, and AWS or Azure where there's no interconnect. PSKs come from Secret Manager."
  type = map(object({
    peer_ips = list(string)
    asn      = number
  }))
  default = {}
}

variable "labels" {
  description = "Labels."
  type        = map(string)
}
