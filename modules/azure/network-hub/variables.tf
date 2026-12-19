variable "region" {
  description = "Region folder: sydney, melbourne or singapore."
  type        = string
}

variable "code" {
  description = "Three-letter region code."
  type        = string
}

variable "location" {
  description = "Azure location."
  type        = string
}

variable "virtual_wan_id" {
  description = "Virtual WAN from azure/network-core."
  type        = string
}

variable "hub_prefix" {
  description = "Hub address prefix, a /23 from the region's shared range."
  type        = string
}

variable "dns_prefix" {
  description = "DNS resolver VNet range, a /24 from the region's shared range."
  type        = string
}

variable "region_block" {
  description = "The region's /13, for firewall rules."
  type        = string
}

variable "environments" {
  description = "The region's environment ranges: env => cidr."
  type        = map(string)
}

variable "onprem_ranges" {
  description = "On-premises ranges."
  type        = list(string)
}

variable "firewall" {
  description = "Hub firewall: azure (Azure Firewall Premium, the default) or paloalto (Cloud NGFW managed from Panorama)."
  type = object({
    type                      = string
    panorama_config_secret_id = optional(string)
    allowed_fqdns             = optional(list(string), [])
  })
  default = { type = "azure" }
  validation {
    condition     = contains(["azure", "paloalto"], var.firewall.type)
    error_message = "firewall.type is azure or paloalto."
  }
  validation {
    condition     = var.firewall.type != "paloalto" || var.firewall.panorama_config_secret_id != null
    error_message = "Palo Alto needs the Panorama registration string in Key Vault."
  }
}

variable "expressroute" {
  description = "ExpressRoute Direct into this hub, MACsec encrypted. Null for none."
  type = object({
    peering_location = string
    bandwidth_gbps   = number
    circuit_gbps     = number
    vlan_id          = number
    peer_asn         = number
    primary_subnet   = string
    secondary_subnet = string
  })
  default = null
}

variable "expressroute_port" {
  description = "Key Vault secret URIs for the MACsec CAK and CKN, and the identity the port reads them with."
  type = object({
    macsec_cak_secret = string
    macsec_ckn_secret = string
    identity_id       = string
  })
  default = null
}

variable "vpn_sites" {
  description = "IPsec sites: on-premises backup and other clouds. name => { ip, asn, bgp_peer, ranges, psk_secret_id }."
  type = map(object({
    ip            = string
    asn           = number
    bgp_peer      = string
    psk_secret_id = string
  }))
  default = {}
}

variable "vpn_psks" {
  description = "Pre-shared keys by site, read from Key Vault by the caller."
  type        = map(string)
  default     = {}
  sensitive   = true
}

variable "dns_forwarders" {
  description = "Conditional forwarding: domain => target DNS IPs (on-premises and other clouds)."
  type        = map(list(string))
  default     = {}
}

variable "private_dns_zone_ids" {
  description = "Central private DNS zones to link to this region's resolver VNet."
  type        = map(string)
  default     = {}
}

variable "extra_vnet_ids" {
  description = "Platform VNets to connect to the hub, such as identity: name => VNet ID."
  type        = map(string)
  default     = {}
}

variable "network_manager_id" {
  description = "AVNM ID, to deploy the security admin rules in this region."
  type        = string
}

variable "security_admin_configuration_id" {
  description = "AVNM security admin configuration to deploy."
  type        = string
}

variable "log_analytics_workspace_id" {
  description = "Operations workspace for firewall and gateway logs."
  type        = string
}

variable "tags" {
  description = "Tags from modules/shared/tags."
  type        = map(string)
  default     = {}
}
