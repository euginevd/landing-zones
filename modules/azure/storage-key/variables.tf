variable "name" {
  description = "Short name of the store, used as kv-lz-<name>-<region> and id-lz-<name>-cmk."
  type        = string
}

variable "region_code" {
  description = "Region code, such as syd."
  type        = string
  default     = "syd"
}

variable "resource_group_name" {
  description = "Resource group the storage account sits in."
  type        = string
}

variable "location" {
  description = "Azure region."
  type        = string
}

variable "tenant_id" {
  description = "Entra tenant ID."
  type        = string
}

variable "tags" {
  description = "Tags."
  type        = map(string)
}

variable "setup_ips" {
  description = "Public IPv4 addresses allowed in for the first build only, before the private endpoints exist. Empty means private only."
  type        = list(string)
  default     = []
  validation {
    condition     = alltrue([for ip in var.setup_ips : can(regex("^[0-9]{1,3}(\\.[0-9]{1,3}){3}$", ip))])
    error_message = "List single addresses, not ranges."
  }
}
