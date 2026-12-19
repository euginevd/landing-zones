mock_provider "aws" {
  source = "../../../tests/modules/mocks/aws"
}

variables {
  name   = "fincrime-aml-agents-prod"
  region = "ap-southeast-2"
  proxy = {
    uri_endpoint              = "https://xks.syd.hsm.arcvault.internal"
    uri_path                  = "/kms/xks/v1"
    vpc_endpoint_service_name = "com.amazonaws.vpce.ap-southeast-2.vpce-svc-0mock000000000001"
  }
  proxy_credential = {
    access_key_id         = "MOCKXKSACCESSKEYID01"
    raw_secret_access_key = "mock-not-a-real-secret-0000000000000000000"
  }
  external_key_id = "arcvault-aml-prod-001"
}

run "key_in_bank_hsm" {
  command = plan

  assert {
    condition     = aws_kms_custom_key_store.this.custom_key_store_type == "EXTERNAL_KEY_STORE" && aws_kms_custom_key_store.this.xks_proxy_connectivity == "VPC_ENDPOINT_SERVICE"
    error_message = "Restricted keys live in the bank's HSMs, reached privately."
  }
}
