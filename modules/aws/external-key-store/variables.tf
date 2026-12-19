variable "name" {
  description = "Key store and key name, team-app-env."
  type        = string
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
  description = "ID of the key in the bank's HSM that backs the KMS key."
  type        = string
}
