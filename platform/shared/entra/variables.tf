variable "tenant_id" {
  description = "Entra tenant ID. Fictional placeholder; supplied by the pipeline."
  type        = string
  default     = "00000000-0000-0000-0000-00000000a7e0"
}

variable "github_repository" {
  description = "Repo trusted by the group-management app."
  type        = string
  default     = "euginevd/landing-zones"
}

variable "pim_approver_object_ids" {
  description = "Object IDs (groups) that approve admin activations, by platform group."
  type        = map(string)
  default = {
    "cld-platform-admin" = "00000000-0000-0000-0000-0000000000b1"
    "cld-sre"            = "00000000-0000-0000-0000-0000000000b2"
    "cld-cloudops"       = "00000000-0000-0000-0000-0000000000b3"
    "cld-security"       = "00000000-0000-0000-0000-0000000000b4"
    "cld-auditors"       = "00000000-0000-0000-0000-0000000000b5"
  }
}

variable "max_activation" {
  description = "Longest admin elevation (ISO 8601). The identity standard caps it at four hours."
  type        = string
  default     = "PT4H"
}
