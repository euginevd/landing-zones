variable "connectors" {
  description = "Tool => azure block from policies/tooling/connectors.yaml (vendor app ID and roles)."
  type = map(object({
    app_id = string
    roles  = list(string)
  }))
  validation {
    condition     = alltrue(flatten([for c in values(var.connectors) : [for r in c.roles : !contains(["Owner", "Contributor", "User Access Administrator"], r)]]))
    error_message = "Tool connectors never get Owner, Contributor or User Access Administrator."
  }
}

variable "scope" {
  description = "Management group the roles are granted at (the group's root, so every subscription is covered)."
  type        = string
}
