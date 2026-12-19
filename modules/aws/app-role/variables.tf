variable "prefix" {
  description = "The account name, app-env (for example amla-dev). Every role name starts with it."
  type        = string
  validation {
    condition     = can(regex("^[a-z]{4}-(sbx|dev|test|prod)$", var.prefix))
    error_message = "prefix is the vended account name: a four-letter app code, a dash and the environment (amla-dev)."
  }
}

variable "name" {
  description = "What the role is for, in lowercase words with dashes (tools, agent-triage). The role is named prefix-name."
  type        = string
  validation {
    condition     = can(regex("^[a-z0-9]+(-[a-z0-9]+)*$", var.name)) && !contains(["deploy", "plan", "agent-gateway", "boundary"], var.name)
    error_message = "name is lowercase words with dashes, and not one of the landing zone's own roles (deploy, plan, agent-gateway)."
  }
}

variable "description" {
  description = "One line on what uses the role."
  type        = string
  default     = null
}

variable "assume_role_policy" {
  description = "Trust policy JSON: who may assume the role, usually one AWS service."
  type        = string
}

variable "permissions_boundary_arn" {
  description = "The vended boundary, from the PERMISSIONS_BOUNDARY_ARN repository variable."
  type        = string
  validation {
    condition     = can(regex("^arn:aws:iam::[0-9]{12}:policy/[a-z]{4}-(sbx|dev|test|prod)-boundary$", var.permissions_boundary_arn))
    error_message = "permissions_boundary_arn must be the vended boundary, arn:aws:iam::<account>:policy/<app>-<env>-boundary. Set it from the PERMISSIONS_BOUNDARY_ARN repository variable."
  }
}

variable "inline_policies" {
  description = "Policy name => policy JSON, attached inline. The boundary still caps what they grant."
  type        = map(string)
  default     = {}
  validation {
    condition = !anytrue(flatten([for doc in values(var.inline_policies) : [
      for st in flatten([try(jsondecode(doc).Statement, [])]) :
      try(st.Effect, "") == "Allow" && length(setintersection(toset(flatten([try(st.Action, [])])), toset(["*", "*:*"]))) > 0 && contains(flatten([try(st.Resource, [])]), "*")
    ]]))
    error_message = "An inline policy allows every action on every resource. Name the actions and resources the role needs (decision aws/0021)."
  }
}

variable "managed_policy_arns" {
  description = "Managed policies to attach. The boundary still caps what they grant."
  type        = list(string)
  default     = []
  validation {
    condition     = !anytrue([for a in var.managed_policy_arns : can(regex("^arn:aws:iam::aws:policy/(AdministratorAccess.*|PowerUserAccess|IAMFullAccess|job-function/.*)$", a))])
    error_message = "AdministratorAccess, PowerUserAccess, IAMFullAccess and job-function policies are refused for app roles. Write a policy with the actions the role needs (decision aws/0021)."
  }
}

variable "max_session_duration" {
  description = "Longest session in seconds."
  type        = number
  default     = 3600
}
