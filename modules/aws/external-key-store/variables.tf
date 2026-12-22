variable "name" {
  description = "Key store and key name, app-env."
  type        = string
}

variable "company" {
  description = "Company in the group that owns the data. Each has its own proxy path and keys, so one can be revoked alone."
  type        = string
  validation {
    condition     = can(regex("^[a-z]{3,12}$", var.company))
    error_message = "company must be 3 to 12 lowercase letters."
  }
}

variable "region" {
  description = "Region for the key store."
  type        = string
}

variable "proxy" {
  description = "Thales CipherTrust XKS proxy, reached privately through a VPC endpoint service."
  type = object({
    uri_endpoint              = string
    uri_path                  = string
    vpc_endpoint_service_name = string
  })
  validation {
    condition     = var.proxy.uri_path == "/${var.company}/kms/xks/v1"
    error_message = "proxy.uri_path must be the company's own area: /<company>/kms/xks/v1."
  }
}

variable "proxy_credential" {
  description = "SigV4 credential the proxy issues; passed in by the pipeline from Secrets Manager, never committed."
  type = object({
    access_key_id         = string
    raw_secret_access_key = string
  })
  sensitive = true
}

variable "external_key_id" {
  description = "ID of the key in the group's HSM that backs the KMS key. Starts with the company."
  type        = string
  validation {
    condition     = startswith(var.external_key_id, "${var.company}-")
    error_message = "external_key_id must start with the company, so a key can't come from another company's area."
  }
}
