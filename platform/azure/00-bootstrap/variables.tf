variable "github_repository" {
  description = "This repo, the only one the pipeline identities trust."
  type        = string
  default     = "euginevd/landing-zones"
}

variable "runner_subnet_ids" {
  description = "Private runner subnets allowed to reach state. Empty until the network layer exists."
  type        = list(string)
  default     = []
}

variable "commit" {
  description = "Git commit SHA, stamped by the pipeline."
  type        = string
  default     = "local"
}
