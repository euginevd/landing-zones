variable "network_account_id" {
  description = "infra-network account ID: IPAM and Network Manager delegated admin."
  type        = string
}

variable "regions" {
  description = "Governed regions: short name => AWS region."
  type        = map(string)
  default = {
    sydney    = "ap-southeast-2"
    melbourne = "ap-southeast-4"
    singapore = "ap-southeast-1"
  }
}

variable "home_region" {
  description = "Home region, where IPAM and the global network are managed."
  type        = string
  default     = "ap-southeast-2"
}

variable "ip_plan" {
  description = "AWS part of the ip-plan module output: region => { block, environments = { env => cidr } }."
  type = map(object({
    block        = string
    environments = map(string)
  }))
}

variable "aws_block" {
  description = "AWS's /11 from the IP plan."
  type        = string
}

variable "environment_ou_arns" {
  description = "Environment => OU ARN that gets that environment's IPAM pools through RAM."
  type        = map(string)
}

variable "asn_range" {
  description = "Private ASN range for Cloud WAN edges."
  type        = string
  default     = "64512-64520"
}

variable "dx_gateway_asn" {
  description = "Amazon-side ASN for the Direct Connect gateway."
  type        = number
  default     = 64600
}

variable "dx_regions" {
  description = "Regions where Direct Connect lands (short names)."
  type        = list(string)
  default     = ["sydney", "melbourne"]
}
