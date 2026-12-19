mock_provider "aws" {
  source = "../../../tests/modules/mocks/aws"
}

override_data {
  target = data.terraform_remote_state.bootstrap
  values = {
    outputs = {
      root_id        = "r-abcd"
      security_ou_id = "ou-abcd-security"
      core_account_ids = {
        "sec-log-archive"      = "200000000001"
        "sec-security-tooling" = "200000000002"
        "sec-backup-vault"     = "200000000003"
        "sec-backup-admin"     = "200000000004"
      }
    }
  }
}

run "org_structure" {
  command = apply

  assert {
    condition = toset([for ou in aws_organizations_organizational_unit.top : ou.name]) == toset([
      "Infrastructure", "Workloads", "Sandbox", "Policy Staging", "Exceptions", "Transitional", "Suspended"
    ])
    error_message = "Top-level OUs must match the spec."
  }
  assert {
    condition     = toset([for ou in aws_organizations_organizational_unit.workloads : ou.name]) == toset(["Prod", "NonProd"])
    error_message = "Workloads must split into Prod and NonProd."
  }
  assert {
    condition     = alltrue([for ou in aws_organizations_organizational_unit.top : ou.parent_id == "r-abcd"])
    error_message = "Top-level OUs must sit under the root."
  }

  # Every OU but Transitional is registered with Control Tower, at one version, so none drift.
  assert {
    condition     = length(aws_controltower_baseline.ou) == length(aws_organizations_organizational_unit.top) + length(aws_organizations_organizational_unit.workloads) - 1 && !contains(keys(aws_controltower_baseline.ou), "transitional")
    error_message = "Every OU except Transitional must be registered with Control Tower."
  }
  assert {
    condition     = length(distinct([for b in aws_controltower_baseline.ou : b.baseline_version])) == 1
    error_message = "All OUs must be on the same baseline version, so none drift."
  }

  # Security services delegated to sec-security-tooling, per the AWS SRA.
  assert {
    condition     = aws_organizations_delegated_administrator.this["guardduty.amazonaws.com"].account_id == "200000000002"
    error_message = "GuardDuty must be delegated to sec-security-tooling."
  }
  assert {
    condition     = aws_organizations_delegated_administrator.this["sso.amazonaws.com"].account_id == output.account_ids["infra-identity"]
    error_message = "Identity Center must be delegated to infra-identity."
  }
  assert {
    condition     = aws_organizations_account.platform["infra-network"].parent_id == output.ou_ids["infrastructure"]
    error_message = "infra-network must sit in the Infrastructure OU."
  }
}
