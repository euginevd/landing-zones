variable "project_id" {
  description = "infra-ai-platform project."
  type        = string
}

variable "org_id" {
  description = "Organisation ID, for the Model Armor floor setting."
  type        = string
}

variable "regions" {
  description = "Regions the gateway runs in: key => location. Australia only."
  type        = map(string)
  default     = { sydney = "australia-southeast1", melbourne = "australia-southeast2" }
  validation {
    condition     = alltrue([for l in values(var.regions) : startswith(l, "australia-southeast")])
    error_message = "Prompts and responses stay in Sydney or Melbourne."
  }
}

variable "network" {
  description = "Hub VPC, the AI subnet range per region and the internal DNS zone."
  type = object({
    project  = string
    vpc      = string
    ai_range = map(string)
    dns_zone = string
    dns_name = string
  })
}

variable "approved_models" {
  description = "Model IDs from GR-13 (vertexai.allowedModels), e.g. publishers/google/models/gemini-3.5-flash."
  type        = list(string)
}

variable "teams" {
  description = "Team => models it may call (from approved_models), tokens a minute, and suspended to stop it (kill switch)."
  type = map(object({
    models            = list(string)
    tokens_per_minute = number
    suspended         = optional(bool, false)
  }))
  default = {}
  validation {
    condition     = alltrue([for t in values(var.teams) : t.tokens_per_minute > 0])
    error_message = "Every team needs a token limit."
  }
  validation {
    condition     = alltrue(flatten([for t in values(var.teams) : [for m in t.models : contains(var.approved_models, m)]]))
    error_message = "Teams can only be given models on the GR-13 approved list."
  }
}

variable "proxy_bundle" {
  description = "Zipped apiproxy/ built by the pipeline; null skips the proxy deployment."
  type        = string
  default     = null
}

variable "labels" {
  description = "Mandatory labels."
  type        = map(string)
}
