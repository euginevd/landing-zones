# KMS external key store for restricted data: key material stays in the group's Thales HSMs, in the company's own area (decision 0069, docs/spec/aws.md section 13).

resource "aws_kms_custom_key_store" "this" {
  region                              = var.region
  custom_key_store_name               = "${var.name}-xks"
  custom_key_store_type               = "EXTERNAL_KEY_STORE"
  xks_proxy_connectivity              = "VPC_ENDPOINT_SERVICE"
  xks_proxy_uri_endpoint              = var.proxy.uri_endpoint
  xks_proxy_uri_path                  = var.proxy.uri_path
  xks_proxy_vpc_endpoint_service_name = var.proxy.vpc_endpoint_service_name
  xks_proxy_authentication_credential {
    access_key_id         = var.proxy_credential.access_key_id
    raw_secret_access_key = var.proxy_credential.raw_secret_access_key
  }
}

# nosemgrep: terraform.aws.security.aws-kms-no-rotation.aws-kms-no-rotation -- AWS doesn't rotate keys in an external key store; the external key manager rotates the key
resource "aws_kms_key" "this" {
  region                  = var.region
  description             = "${var.name} restricted data key, external key store"
  custom_key_store_id     = aws_kms_custom_key_store.this.id
  xks_key_id              = var.external_key_id
  deletion_window_in_days = 30
}

resource "aws_kms_alias" "this" {
  region        = var.region
  name          = "alias/${var.name}-restricted"
  target_key_id = aws_kms_key.this.key_id
}
