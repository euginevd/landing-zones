variable "resource_group_name" {
  description = "Resource group for Front Door, in infra-connectivity."
  type        = string
}

variable "location" {
  description = "Region for the resource group."
  type        = string
}

variable "reef_mg_id" {
  description = "Group root management group, where the edge policies are assigned."
  type        = string
}

variable "online_mg_id" {
  description = "Online management group, where public IPs are only allowed behind Application Gateway WAF."
  type        = string
}

variable "rate_limit_per_minute" {
  description = "Requests per minute from one client IP before Front Door blocks it."
  type        = number
  default     = 1000
}

variable "log_analytics_workspace_id" {
  description = "Operations workspace for Front Door and WAF logs."
  type        = string
}

variable "tags" {
  description = "Tags from modules/shared/tags."
  type        = map(string)
  default     = {}
}
