variable "name" {
  description = "Stack name."
  type        = string
}

variable "records" {
  description = "Prod record sets to protect from change and deletion."
  type = list(object({
    zone_id = string
    name    = string
    type    = string
  }))
}
