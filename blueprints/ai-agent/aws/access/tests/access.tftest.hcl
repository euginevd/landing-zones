mock_provider "aws" {
  source = "../../../../tests/modules/mocks/aws"
}

override_data {
  target = data.terraform_remote_state.identity
  values = {
    outputs = {
      identity_center_instance_arn = "arn:aws:sso:::instance/ssoins-mock000000000001"
      identity_store_id            = "d-mock000001"
      permission_set_arns          = { "lz-readonly" = "arn:aws:sso:::permissionSet/ssoins-mock000000000001/ps-readonly0000001" }
    }
  }
}

variables {
  account_id     = "300000000001"
  readonly_group = "cld-fincrime-aml-agents-prod-readonly"
}

run "readonly" {
  command = plan
  assert {
    condition     = contains(output.groups, "cld-fincrime-aml-agents-prod-readonly") && length(output.groups) == 1
    error_message = "The team's group gets read-only."
  }
}
