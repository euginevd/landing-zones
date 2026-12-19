variable "connectors" {
  description = "Tool => aws block from policies/tooling/connectors.yaml (principal, external_id, managed_policies)."
  type = map(object({
    principal        = string
    external_id      = string
    managed_policies = list(string)
  }))
}

variable "server_agents" {
  description = "Agent => Distributor package name, installed on every managed instance."
  type        = map(string)
  default     = {}
}

variable "target_ou_ids" {
  description = "OUs whose accounts get the connector roles and agents (the root for all)."
  type        = list(string)
}

variable "home_region" {
  description = "Region the IAM roles deploy from (IAM is global)."
  type        = string
}

variable "regions" {
  description = "Regions where agents are installed."
  type        = list(string)
}
