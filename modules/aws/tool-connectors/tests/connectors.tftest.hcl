mock_provider "aws" {
  source = "../../../tests/modules/mocks/aws"
}

variables {
  connectors = {
    wiz    = { principal = "arn:aws:iam::000000000101:role/wiz-access-connector", external_id = "arcvault-wiz-0001", managed_policies = ["SecurityAudit", "ViewOnlyAccess"] }
    qualys = { principal = "arn:aws:iam::000000000102:root", external_id = "arcvault-qualys-0001", managed_policies = ["SecurityAudit"] }
  }
  server_agents = { cortex-xdr = "PaloAltoNetworks-CortexXDR", qualys-agent = "QualysCloudAgent" }
  target_ou_ids = ["r-abcd"]
  home_region   = "ap-southeast-2"
  regions       = ["ap-southeast-2", "ap-southeast-4"]
}

run "connectors" {
  command = apply
  assert {
    condition     = output.template.Resources.RoleWiz.Properties.AssumeRolePolicyDocument.Statement[0].Condition.StringEquals["sts:ExternalId"] == "arcvault-wiz-0001"
    error_message = "Each vendor role needs its external ID, so no other customer of the vendor can use it."
  }
  assert {
    condition     = contains(output.template.Resources.RoleWiz.Properties.ManagedPolicyArns, "arn:aws:iam::aws:policy/job-function/ViewOnlyAccess")
    error_message = "Wiz is read-only."
  }
  assert {
    condition     = length(output.agents) == 2 && length(aws_cloudformation_stack_set_instance.agents) == 2
    error_message = "EDR and vulnerability agents go to every managed instance in every region."
  }
}
