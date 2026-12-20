variable "platform_admin_group_object_id" {
  description = "Object ID of the cld-platform-admin Entra group (PIM for Groups), which gets Owner at the tenant root."
  type        = string
}

variable "github_repository" {
  description = "This repo, the only one the pipeline identities trust."
  type        = string
  default     = "euginevd/landing-zones"
}

variable "runner_subnet_ids" {
  description = "Extra runner subnets allowed to reach state. Leave empty when runners use the private endpoints in 50-network."
  type        = list(string)
  default     = []
}

variable "commit" {
  description = "Git commit SHA, stamped by the pipeline."
  type        = string
  default     = "local"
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
