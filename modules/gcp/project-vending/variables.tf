variable "name" {
  description = "Project name, <team>-<app>-<env>; the project ID adds the group prefix."
  type        = string
}

variable "prefix" {
  description = "Project ID prefix."
  type        = string
}

variable "org_id" {
  description = "Organisation ID."
  type        = string
}

variable "billing_account" {
  description = "Billing account ID."
  type        = string
}

variable "folders" {
  description = "Target environment folder and the Decommissioned folder (folders/<id>)."
  type = object({
    environment    = string
    decommissioned = string
  })
}

variable "network" {
  description = "Shared VPC host, VPC, reserved range for this environment and region, and subnet size. Null for Sandbox."
  type = object({
    host_project  = string
    vpc           = string
    region        = string
    parent_range  = string
    prefix_length = optional(number, 22)
  })
  default = null
}

variable "github" {
  description = "Team repo and the environment its deploy SA trusts; pool is the seed's workload identity pool."
  type = object({
    owner       = string
    repository  = string
    environment = string
    pool        = string
  })
}

variable "team_group" {
  description = "Team's Entra read-only group email, provisioned to Cloud Identity by SCIM."
  type        = string
}

variable "pipeline_group" {
  description = "Group of deploy service accounts exempt from GR-05."
  type        = string
  default     = "cld-pipelines@reef.example.com"
}

variable "grantable_roles" {
  description = "Roles the team's deploy SA may grant inside its project."
  type        = list(string)
  default     = ["roles/viewer", "roles/logging.viewer", "roles/monitoring.viewer", "roles/run.invoker", "roles/aiplatform.user", "roles/storage.objectViewer", "roles/secretmanager.secretAccessor"]
}

variable "approved_services" {
  description = "GR-11 approved services; null skips the check."
  type        = list(string)
  default     = null
}

variable "apis" {
  description = "APIs to enable."
  type        = list(string)
  validation {
    condition     = var.approved_services == null || alltrue([for a in var.apis : contains(var.approved_services, a)])
    error_message = "Only services on the GR-11 approved list can be enabled; ask for a risk assessment to add one."
  }
  default = ["compute.googleapis.com", "run.googleapis.com", "storage.googleapis.com", "secretmanager.googleapis.com", "cloudkms.googleapis.com", "logging.googleapis.com", "monitoring.googleapis.com", "iam.googleapis.com", "iamcredentials.googleapis.com", "backupdr.googleapis.com", "osconfig.googleapis.com"]
}

variable "budget" {
  description = "Monthly budget in the billing currency, and who is told."
  type = object({
    amount   = number
    contacts = list(string)
  })
}

variable "contacts" {
  description = "Team mailboxes for Google's security, technical and billing notices (Essential Contacts). phone is unused here."
  type = object({
    security   = string
    billing    = string
    operations = string
    phone      = string
  })
  validation {
    condition     = alltrue([for e in [var.contacts.security, var.contacts.billing, var.contacts.operations] : can(regex("^[^@\\s]+@[^@\\s]+\\.[^@\\s]+$", e))])
    error_message = "Each contact must be an email address."
  }
}

variable "decommission" {
  description = "Date (YYYY-MM-DD) decommissioning starts, or null."
  type        = string
  default     = null
}

variable "hold_days" {
  description = "Days in Decommissioned before the project is deleted. Google then keeps it recoverable for 30 more."
  type        = number
  default     = 30
}

variable "labels" {
  description = "The eight labels plus backup-tier."
  type        = map(string)
}
