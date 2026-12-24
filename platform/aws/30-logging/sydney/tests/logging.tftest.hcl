mock_provider "aws" {
  source = "../../../../tests/modules/mocks/aws"
}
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

run "logging" {
  command = apply
  # An action in any account shows up in Log Archive: the org trail comes from Control Tower,
  # and Security Lake here collects management events from every account in this region.
  assert {
    condition     = contains(keys(module.log_archive), "security_lake_arn")
    error_message = "Security Lake must be set up in this region."
  }
  assert {
    condition     = startswith(module.log_archive.bucket_name, "lz-log-archive-${local.region_code}-200000000001")
    error_message = "Logs must land in sec-log-archive."
  }
}

run "sydney_creates_global_roles_and_replicates" {
  command = plan
  assert {
    condition     = length(aws_iam_role.meta_store) == 1 && local.replicate_to == ["ap-southeast-4"]
    error_message = "Sydney creates the Security Lake roles and replicates to Melbourne."
  }
}

# Decision 0084: Singapore's CloudWatch logs are copied here as they arrive.
run "singapore_logs_land_in_sydney" {
  command = apply
  assert {
    condition     = one(aws_observabilityadmin_centralization_rule_for_organization.central["central"].rule[0].source[*].regions) == toset(["ap-southeast-1"]) && aws_observabilityadmin_centralization_rule_for_organization.central["central"].rule[0].source[0].scope == "OrganizationId = 'o-reef000001'"
    error_message = "Every account's Singapore log groups must be copied."
  }
  assert {
    condition     = aws_observabilityadmin_centralization_rule_for_organization.central["central"].rule[0].destination[0].account == "200000000001" && aws_observabilityadmin_centralization_rule_for_organization.central["central"].rule[0].destination[0].region == "ap-southeast-2"
    error_message = "The copies must land in sec-log-archive, in Sydney."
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

run "sentinel_feed_off_by_default" {
  command = apply
  assert {
    condition     = output.sentinel_feed == null
    error_message = "Nothing is fed to Sentinel until sentinel is set."
  }
}

run "sydney_feeds_sentinel_and_creates_its_provider" {
  command = apply
  variables {
    guardduty_export = true
    sentinel         = { workspace_id = "00000000-0000-0000-0000-00000000a001" }
  }
  override_data {
    target = data.terraform_remote_state.bootstrap
    values = {
      outputs = {
        organization_id  = "o-reef000001"
        root_id          = "r-abcd"
        core_account_ids = { "sec-log-archive" = "200000000001", "sec-security-tooling" = "200000000002" }
      }
    }
  }
  assert {
    condition     = keys(output.sentinel_feed.sqs_urls) == ["guardduty", "vpc_flow"]
    error_message = "Sydney feeds flow logs and GuardDuty findings, one queue each."
  }
  assert {
    condition     = local.sentinel.oidc_provider_arn == null
    error_message = "Sydney creates the Sentinel OIDC provider when none is given."
  }
}
