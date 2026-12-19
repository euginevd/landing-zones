variable "group_prefix" {
  description = "Group name prefix, cld-team-app-env (from shared/naming)."
  type        = string
  validation {
    condition     = can(regex("^cld-[a-z0-9-]+$", var.group_prefix))
    error_message = "group_prefix must start with cld- and use lowercase letters, digits and dashes."
  }
}

variable "roles" {
  description = "Roles to create a group for. Team members get readonly; deploy access is the pipeline's alone."
  type        = list(string)
  default     = ["readonly"]
  validation {
    condition     = alltrue([for r in var.roles : contains(["readonly", "operator", "admin"], r)])
    error_message = "roles may be readonly, operator or admin."
  }
}

variable "owners" {
  description = "Object IDs that own the groups: the pipeline's group-management app."
  type        = list(string)
  default     = []
}

variable "description" {
  description = "What the groups are for, for example the ServiceNow request number."
  type        = string
  default     = "Created by landing-zones vending"
}
