variable "region" {
  description = "AWS region for this hub."
  type        = string
}

variable "region_code" {
  description = "Short region code used in names (syd, mel, sin)."
  type        = string
}

variable "azs" {
  description = "Two availability zones for the hub."
  type        = list(string)
  validation {
    condition     = length(var.azs) == 2
    error_message = "The hub runs in exactly two availability zones."
  }
}

variable "shared_cidr" {
  description = "This region's shared-environment range from the IP plan; hub VPCs are carved from it."
  type        = string
}

variable "core_network_id" {
  description = "Cloud WAN core network ID."
  type        = string
}

variable "core_network_arn" {
  description = "Cloud WAN core network ARN, for routes."
  type        = string
}

variable "dx_gateway_id" {
  description = "Direct Connect gateway ID."
  type        = string
}

variable "org_arn" {
  description = "Organisation ARN; the Route 53 Profile is shared with the whole org through RAM."
  type        = string
}

variable "firewall_vendor" {
  description = "native (AWS Network Firewall) or paloalto (Palo Alto Cloud NGFW through a Gateway Load Balancer endpoint)."
  type        = string
  default     = "native"
  validation {
    condition     = contains(["native", "paloalto"], var.firewall_vendor)
    error_message = "firewall_vendor must be native or paloalto."
  }
}

variable "ngfw_endpoint_service_name" {
  description = "Cloud NGFW endpoint service name, when firewall_vendor is paloalto."
  type        = string
  default     = null
}

variable "egress_allowed_domains" {
  description = "Domains the hub lets out to the internet (TLS SNI and HTTP host). Everything else is dropped."
  type        = list(string)
  default     = [".amazonaws.com", ".github.com", ".githubusercontent.com", ".microsoft.com", ".googleapis.com", ".paloaltonetworks.com", ".wiz.io"]
}

variable "interface_endpoints" {
  description = "Interface endpoints shared from this region's endpoints VPC."
  type        = list(string)
  default = [
    "sts", "kms", "logs", "monitoring", "ssm", "ssmmessages", "ec2messages", "secretsmanager", "ecr.api", "ecr.dkr",
    "bedrock-runtime", "bedrock-agent", "bedrock-agent-runtime", "bedrock-agentcore", "bedrock-agentcore.gateway",
    "bedrock-agentcore-control", "execute-api", "states", "events", "appconfigdata",
    "cognito-idp", "textract",
  ]
}

variable "internal_cidrs" {
  description = "Private ranges reachable through the core network (all clouds and on-premises)."
  type        = list(string)
  default     = ["10.0.0.0/8", "172.16.0.0/12"]
}

variable "dns_forwarders" {
  description = "Domain => DNS server IPs to forward to (on-premises, Azure, GCP)."
  type        = map(list(string))
  default     = {}
}

variable "direct_connect" {
  description = "Direct Connect into this region, encrypted with MACsec, with VPN backup. Null for none."
  type = object({
    location          = string
    bandwidth         = string
    macsec_secret_arn = string
    vlan              = number
    customer_asn      = number
    vpn_peer_ip       = string
  })
  default = null
}

variable "cloud_vpn_peers" {
  description = "IPsec fallback to other clouds where AWS Interconnect - multicloud isn't offered: name => { ip, asn }."
  type = map(object({
    ip  = string
    asn = number
  }))
  default = {}
}

variable "log_retention_days" {
  description = "Days to keep firewall logs in this region's CloudWatch. One day in Singapore, whose logs are copied to Sydney as they arrive (decision 0084)."
  type        = number
  default     = 90
}
