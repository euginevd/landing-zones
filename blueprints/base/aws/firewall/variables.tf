variable "account_name" {
  description = "Account name, app-env. Labels the entries."
  type        = string
}

variable "region" {
  description = "Region folder this tenant folder is for: sydney, melbourne or singapore."
  type        = string
}

variable "cidr" {
  description = "The app's VPC range (from the workload part)."
  type        = string
}

variable "destinations" {
  description = "Approved destinations from the request, for example microsoft-sign-in and github."
  type        = set(string)
  default     = []
}

variable "on_prem" {
  description = "Lets the on-premises networks reach the app on 443. From the request's network.onPrem."
  type        = bool
  default     = false
}

variable "decommission" {
  description = "True takes the app off every list (step 2 of decommissioning)."
  type        = bool
  default     = false
}

variable "state_bucket" {
  description = "Platform state bucket."
  type        = string
  default     = "reef-lz-tfstate-syd"
}

variable "home_region" {
  description = "Home region."
  type        = string
  default     = "ap-southeast-2"
}
