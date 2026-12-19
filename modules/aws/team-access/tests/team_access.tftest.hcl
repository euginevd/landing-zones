mock_provider "aws" {
  source = "../../../tests/modules/mocks/aws"
}

variables {
  account_id        = "300000000001"
  instance_arn      = "arn:aws:sso:::instance/ssoins-mock000000000001"
  identity_store_id = "d-mock000001"
  assignments = {
    "cld-fincrime-aml-agents-prod-readonly" = "arn:aws:sso:::permissionSet/ssoins-mock000000000001/ps-readonly0000001"
  }
}

run "readonly_only" {
  command = plan

  assert {
    condition     = alltrue([for a in aws_ssoadmin_account_assignment.this : endswith(a.permission_set_arn, "ps-readonly0000001") && a.target_id == "300000000001"])
    error_message = "The team gets read-only on its own account only."
  }
}
