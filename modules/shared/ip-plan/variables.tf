variable "onprem_ranges" {
  description = "Existing on-premises ranges, kept as they are and owned by the network team. Fictional."
  type        = list(string)
  default     = ["10.0.0.0/12", "10.16.0.0/12", "172.16.0.0/12"]
}

variable "cloud_blocks" {
  description = "One /11 per cloud (docs/spec/network.md section 1)."
  type        = map(string)
  default = {
    aws   = "10.64.0.0/11"
    azure = "10.96.0.0/11"
    gcp   = "10.128.0.0/11"
  }
}

variable "regions" {
  description = "Region folders, in block order. A fourth /13 per cloud is held in reserve for a new region."
  type        = list(string)
  default     = ["sydney", "melbourne", "singapore"]
}

variable "environments" {
  description = "Per-region split into /15s, in order."
  type        = list(string)
  default     = ["prod", "nonprod", "shared", "sandbox"]
}
