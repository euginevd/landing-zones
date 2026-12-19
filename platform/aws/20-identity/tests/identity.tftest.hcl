mock_provider "aws" {
  source = "../../../tests/modules/mocks/aws"
}

mock_provider "aws" {
  alias  = "identity"
  source = "../../../tests/modules/mocks/aws"
}

override_data {
  target = data.terraform_remote_state.org
  values = {
    outputs = {
      account_ids = {
        "sec-log-archive"      = "200000000001"
        "sec-security-tooling" = "200000000002"
        "infra-identity"       = "200000000010"
        "infra-network"        = "200000000011"
      }
      ou_ids = { security = "ou-abcd-security" }
    }
  }
}

override_data {
  target = data.terraform_remote_state.bootstrap
  values = { outputs = { root_id = "r-abcd" } }
}

run "identity" {
  command = apply

  # Each group gets exactly its permission set, and nothing more.
  assert {
    condition = alltrue([
      for k, a in aws_ssoadmin_account_assignment.platform :
      a.permission_set_arn == aws_ssoadmin_permission_set.this[split("|", k)[0]].arn
    ])
    error_message = "Every assignment must use its group's own permission set."
  }
  assert {
    condition     = length(aws_ssoadmin_account_assignment.platform) == 5 * 4
    error_message = "Five platform groups in each of the four platform accounts."
  }
  assert {
    condition     = toset([for k, v in aws_ssoadmin_managed_policy_attachment.this : v.managed_policy_arn if startswith(k, "lz-readonly|")]) == toset(["arn:aws:iam::aws:policy/job-function/ViewOnlyAccess"])
    error_message = "Team members get view-only access, nothing else."
  }
  assert {
    condition     = length([for k, v in aws_ssoadmin_managed_policy_attachment.this : k if endswith(k, "|AdministratorAccess")]) == 1
    error_message = "Only the platform admin set holds AdministratorAccess."
  }
  assert {
    condition     = aws_ssoadmin_permission_set.this["lz-platform-admin"].session_duration == "PT4H"
    error_message = "Admin sessions expire after four hours."
  }
  assert {
    condition     = alltrue([for p in aws_ssoadmin_permission_set.this : contains(["PT4H", "PT8H"], p.session_duration)])
    error_message = "Sessions are kept short."
  }

  # No member account has a root password.
  assert {
    condition     = toset(aws_iam_organizations_features.root_access.enabled_features) == toset(["RootCredentialsManagement", "RootSessions"])
    error_message = "Centralised root access management must be on."
  }

  # Replicated to Melbourne with a multi-Region key.
  assert {
    condition     = aws_ssoadmin_region.melbourne.region_name == "ap-southeast-4" && aws_kms_key.identity_center.multi_region
    error_message = "Identity Center must replicate to Melbourne with a multi-Region key."
  }
  assert {
    condition     = length(aws_directory_service_directory.this) == 0
    error_message = "Managed AD is phase two and off by default."
  }
}
