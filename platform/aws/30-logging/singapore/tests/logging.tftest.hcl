mock_provider "aws" {
  alias  = "management"
  source = "../../../../tests/modules/mocks/aws"
}
mock_provider "aws" {
  alias  = "observability"
  source = "../../../../tests/modules/mocks/aws"
}

override_data {
  target = data.terraform_remote_state.org
  values = {
    outputs = { account_ids = { "infra-observability" = "200000000016" } }
  }
}

override_data {
  target = data.terraform_remote_state.bootstrap
  values = {
    outputs = {
      organization_id  = "o-reef000001"
      root_id          = "r-abcd"
      core_account_ids = { "sec-log-archive" = "200000000001" }
    }
  }
}

# Decision 0084: nothing here holds logs, so nothing here is Confidential (GR-08).
run "singapore_keeps_no_logs" {
  command = plan
  assert {
    condition     = module.tags.tags["data-classification"] == "internal"
    error_message = "Confidential data can't sit in Singapore."
  }
  assert {
    condition     = length(regexall("log-archive-region|aws_s3_bucket|aws_securitylake|aws_cloudwatch_log_group", join("", [for f in fileset(path.module, "*.tf") : file("${path.module}/${f}")]))) == 0
    error_message = "Singapore has no log store of its own: its logs land in Sydney."
  }
}

run "metrics_logs_and_traces_reach_observability" {
  command = plan

  assert {
    condition     = jsondecode(aws_oam_sink_policy.this.policy).Statement[0].Condition.StringEquals["aws:PrincipalOrgID"] == "o-reef000001"
    error_message = "Only accounts in the org can link to the sink."
  }
  assert {
    condition     = one(aws_cloudformation_stack_instances.oam_link.deployment_targets).organizational_unit_ids == toset(["r-abcd"])
    error_message = "Every account, including new ones, links to the sink."
  }
}
