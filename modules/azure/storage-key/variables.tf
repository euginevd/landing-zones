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
