variable "github_owners" {
  description = "GitHub owners allowed to use the pool: the platform repo's owner and the bank's org for team repos."
  type        = list(string)
  default     = ["euginevd", "arcvault"]
}

variable "commit" {
  description = "Git commit SHA, stamped by the pipeline."
  type        = string
  default     = "local"
}
