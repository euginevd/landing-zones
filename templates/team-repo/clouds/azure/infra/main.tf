# Start here. Put every resource in a resource group that carries the mandatory tags; policy copies them down.
variable "location" {
  type    = string
  default = "australiaeast"
}

variable "tags" {
  description = "Mandatory tags, set by the pipeline from repository variables."
  type        = map(string)
}
