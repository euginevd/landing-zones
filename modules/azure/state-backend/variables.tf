variable "resource_group_name" {
  description = "Resource group for state."
  type        = string
}

variable "storage_account_name" {
  description = "Globally unique storage account name."
  type        = string
  validation {
    condition     = can(regex("^[a-z0-9]{3,24}$", var.storage_account_name))
    error_message = "Storage account names are 3 to 24 lowercase letters or digits."
  }
}

variable "key_vault_name" {
  description = "Key Vault holding the state encryption key."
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

variable "allowed_subnet_ids" {
  description = "Runner subnets allowed through the storage firewall. Empty means private endpoint only."
  type        = list(string)
  default     = []
}

variable "retention_days" {
  description = "Soft delete and version retention for state blobs."
  type        = number
  default     = 90
}

variable "tags" {
  description = "Tags from modules/shared/tags."
  type        = map(string)
  default     = {}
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
