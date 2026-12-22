mock_provider "aws" {
  source = "../../../tests/modules/mocks/aws"
}

variables {
  name    = "amla-prod"
  company = "bank"
  region  = "ap-southeast-2"
  proxy = {
    uri_endpoint              = "https://xks.syd.hsm.reef.internal"
    uri_path                  = "/bank/kms/xks/v1"
    vpc_endpoint_service_name = "com.amazonaws.vpce.ap-southeast-2.vpce-svc-0mock000000000001"
  }
  proxy_credential = {
    access_key_id         = "MOCKXKSACCESSKEYID01"
    raw_secret_access_key = "mock-not-a-real-secret-0000000000000000000"
  }
  external_key_id = "bank-aml-prod-001"
}

run "key_in_reef_hsm" {
  command = plan

  assert {
    condition     = aws_kms_custom_key_store.this.custom_key_store_type == "EXTERNAL_KEY_STORE" && aws_kms_custom_key_store.this.xks_proxy_connectivity == "VPC_ENDPOINT_SERVICE"
    error_message = "Restricted keys live in the group's HSMs, reached privately."
  }
}

# Two companies share no path and no key, so revoking one leaves the other working.
run "another_company_has_its_own_area" {
  command = plan
  variables {
    name            = "tcla-prod"
    company         = "travel"
    external_key_id = "travel-claims-prod-001"
    proxy = {
      uri_endpoint              = "https://xks-travel.syd.hsm.reef.internal"
      uri_path                  = "/travel/kms/xks/v1"
      vpc_endpoint_service_name = "com.amazonaws.vpce.ap-southeast-2.vpce-svc-0mock000000000002"
    }
  }
  assert {
    condition     = aws_kms_custom_key_store.this.xks_proxy_uri_path != run.key_in_reef_hsm.proxy_path && aws_kms_key.this.xks_key_id == "travel-claims-prod-001"
    error_message = "Each company must have its own proxy path and key."
  }
}

run "refuses_another_companys_area" {
  command = plan
  variables {
    company = "travel"
  }
  expect_failures = [var.proxy, var.external_key_id]
}
