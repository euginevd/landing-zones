# Start here. Every resource carries the mandatory labels; the org policy and pipeline check them.
variable "project_id" {
  type = string
}

variable "region" {
  type    = string
  default = "australia-southeast1"
}

variable "labels" {
  description = "Mandatory labels, set by the pipeline from repository variables."
  type        = map(string)
}
