variable "org_id" {
  description = "Organisation the roles are granted at."
  type        = string
}

variable "connectors" {
  description = "Tool => gcp block from policies/tooling/connectors.yaml (vendor member and roles)."
  type = map(object({
    member = string
    roles  = list(string)
  }))
  validation {
    condition     = alltrue(flatten([for c in values(var.connectors) : [for r in c.roles : !contains(["roles/owner", "roles/editor", "roles/resourcemanager.organizationAdmin"], r)]]))
    error_message = "Tool connectors never get owner, editor or organisation admin."
  }
}

variable "server_agents" {
  description = "Agent => Linux and Windows package names, from the group's Artifactory mirror."
  type = map(object({
    linux   = string
    windows = string
  }))
  default = {}
}

variable "agent_folders" {
  description = "Folders whose servers get the agents."
  type        = list(string)
  default     = []
}

variable "artifactory" {
  description = "Artifactory mirror URLs for agent packages."
  type = object({
    apt = string
    yum = string
    goo = string
  })
  default = {
    apt = "https://artifactory.reef.internal/artifactory/debian-agents"
    yum = "https://artifactory.reef.internal/artifactory/rpm-agents"
    goo = "https://artifactory.reef.internal/artifactory/api/nuget/googet-agents"
  }
}
