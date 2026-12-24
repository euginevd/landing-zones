mock_provider "aws" {
  source = "../../../tests/modules/mocks/aws"
}
mock_provider "aws" {
  alias  = "security"
  source = "../../../tests/modules/mocks/aws"
}
mock_provider "aws" {
  alias  = "backup_vault"
  source = "../../../tests/modules/mocks/aws"
}
mock_provider "aws" {
  alias  = "backup_admin"
  source = "../../../tests/modules/mocks/aws"
}
mock_provider "aws" {
  alias  = "ai_platform"
  source = "../../../tests/modules/mocks/aws"
}
mock_provider "aws" {
  alias  = "shared_services"
  source = "../../../tests/modules/mocks/aws"
}
mock_provider "aws" {
  alias  = "recovery"
  source = "../../../tests/modules/mocks/aws"
}
mock_provider "aws" {
  alias  = "forensics"
  source = "../../../tests/modules/mocks/aws"
}

variables {
  mpa_approval_team_arn = "arn:aws:mpa:us-east-1:300000000001:approval-team/lz-backup-recovery"
}

override_data {
  target = data.terraform_remote_state.bootstrap
  values = {
    outputs = {
      organization_id  = "o-reef000001"
      root_id          = "r-abcd"
      landing_zone_arn = "arn:aws:controltower:ap-southeast-2:111111111111:landingzone/MOCK"
      core_account_ids = { "sec-log-archive" = "200000000001" }
    }
  }
}

override_data {
  target = data.terraform_remote_state.org
  values = {
    outputs = {
      account_ids = {
        "sec-log-archive"       = "200000000001"
        "sec-security-tooling"  = "200000000002"
        "sec-backup-vault"      = "200000000003"
        "sec-backup-admin"      = "200000000004"
        "infra-network"         = "200000000011"
        "infra-shared-services" = "200000000012"
        "infra-ai-platform"     = "200000000013"
        "sec-forensics"         = "200000000005"
        "sec-recovery"          = "200000000006"
      }
      ou_ids = {
        security          = "ou-abcd-security"
        infrastructure    = "ou-abcd-infra"
        workloads         = "ou-abcd-workloads"
        workloads_prod    = "ou-abcd-prod"
        workloads_nonprod = "ou-abcd-nonprod"
        sandbox           = "ou-abcd-sandbox"
        policy_staging    = "ou-abcd-staging"
        exceptions        = "ou-abcd-exceptions"
        transitional      = "ou-abcd-transitional"
        suspended         = "ou-abcd-suspended"
      }
      ou_arns = { workloads = "arn:aws:organizations::111111111111:ou/o-reef000001/ou-abcd-workloads" }
    }
  }
}

run "global_shares_and_shared_endpoints_allowed" {
  command = apply

  # Cloud WAN core networks can only be shared from us-east-1, so GR-01 must let RAM shares through.
  assert {
    condition     = contains(jsondecode(aws_organizations_policy.this["lz-scp-baseline"].content).Statement[0].NotAction, "ram:CreateResourceShare")
    error_message = "GR-01 must allow the core network's RAM share from us-east-1."
  }
  # Every interface endpoint the hubs share is for an approved service (GR-11).
  assert {
    condition     = strcontains(aws_organizations_policy.this["lz-scp-approved-services"].content, "\"appconfig:*\"")
    error_message = "AppConfig has a shared endpoint, so it must be an approved service."
  }
}

run "deploy_roles_cannot_change_their_own_trust" {
  command = apply

  # GR-05: pipeline roles and OIDC providers change only through the platform deploy role, vending or break-glass.
  assert {
    condition = (
      jsondecode(aws_organizations_policy.this["lz-scp-pipeline-only"].content).Statement[1].Effect == "Deny" &&
      contains(jsondecode(aws_organizations_policy.this["lz-scp-pipeline-only"].content).Statement[1].Action, "iam:UpdateAssumeRolePolicy") &&
      contains(jsondecode(aws_organizations_policy.this["lz-scp-pipeline-only"].content).Statement[1].Resource, "arn:aws:iam::*:role/*-deploy") &&
      contains(jsondecode(aws_organizations_policy.this["lz-scp-pipeline-only"].content).Statement[1].Resource, "arn:aws:iam::*:oidc-provider/*")
    )
    error_message = "Deploy roles must be protected from changing their own trust and permissions."
  }
  assert {
    condition     = !contains(jsondecode(aws_organizations_policy.this["lz-scp-pipeline-only"].content).Statement[1].Condition.ArnNotLike["aws:PrincipalARN"], "arn:aws:iam::*:role/*-deploy")
    error_message = "Team deploy roles must not be exempt from the identity protection."
  }
}

# GR-05 and decision aws/0021: outside the platform's own identities, every role carries a vended boundary that stays on.
run "team_roles_stay_inside_their_boundary" {
  command = apply

  assert {
    condition = (
      jsondecode(aws_organizations_policy.this["lz-scp-pipeline-only"].content).Statement[2].Effect == "Deny" &&
      contains(jsondecode(aws_organizations_policy.this["lz-scp-pipeline-only"].content).Statement[2].Action, "iam:CreateRole") &&
      jsondecode(aws_organizations_policy.this["lz-scp-pipeline-only"].content).Statement[2].Condition.ArnNotLike["iam:PermissionsBoundary"] == "arn:aws:iam::$${aws:PrincipalAccount}:policy/*-boundary" &&
      !contains(jsondecode(aws_organizations_policy.this["lz-scp-pipeline-only"].content).Statement[2].Condition.ArnNotLike["aws:PrincipalARN"], "arn:aws:iam::*:role/*-deploy")
    )
    error_message = "Team deploy roles must not create or change a role without its account's boundary."
  }
  assert {
    condition = (
      contains(jsondecode(aws_organizations_policy.this["lz-scp-pipeline-only"].content).Statement[5].Action, "iam:DeleteRolePermissionsBoundary") &&
      contains(jsondecode(aws_organizations_policy.this["lz-scp-pipeline-only"].content).Statement[5].Resource, "arn:aws:iam::*:policy/*-boundary")
    )
    error_message = "Only the platform may take a boundary off a role or change a boundary policy."
  }
  assert {
    condition = (
      jsondecode(aws_organizations_policy.this["lz-scp-pipeline-only"].content).Statement[3].Sid == "GR05AppRolesNamedForTheirApp" &&
      jsondecode(aws_organizations_policy.this["lz-scp-pipeline-only"].content).Statement[3].NotResource == "arn:aws:iam::*:role/$${aws:PrincipalTag/lz-role-prefix}-*" &&
      contains(jsondecode(aws_organizations_policy.this["lz-scp-pipeline-only"].content).Statement[3].Action, "iam:CreateRole")
    )
    error_message = "A team deploy role must only make roles named with its own lz-role-prefix, so it holds even if the deploy role's policy is wrong."
  }
  assert {
    condition = (
      jsondecode(aws_organizations_policy.this["lz-scp-pipeline-only"].content).Statement[4].Sid == "GR05NoAdminPolicies" &&
      contains(jsondecode(aws_organizations_policy.this["lz-scp-pipeline-only"].content).Statement[4].Condition.ArnLike["iam:PolicyARN"], "arn:aws:iam::aws:policy/AdministratorAccess") &&
      !contains(jsondecode(aws_organizations_policy.this["lz-scp-pipeline-only"].content).Statement[4].Condition.ArnNotLike["aws:PrincipalARN"], "arn:aws:iam::*:role/*-deploy")
    )
    error_message = "No one but the platform's identity admins attaches AdministratorAccess or another admin policy."
  }
}

run "team_deploy_roles_never_identity_admins" {
  command = plan
  variables {
    identity_admin_roles = ["arn:aws:iam::*:role/lz-deploy", "arn:aws:iam::*:role/*-deploy"]
  }
  expect_failures = [var.identity_admin_roles]
}

run "people_cannot_write_outside_sandbox" {
  command = apply

  # GR-05 is attached to every OU except Sandbox and Transitional (Workloads is covered by its children).
  assert {
    condition     = !contains([for k, a in aws_organizations_policy_attachment.this : a.target_id if startswith(k, "lz-scp-pipeline-only|")], "ou-abcd-sandbox") && !contains([for k, a in aws_organizations_policy_attachment.this : a.target_id if startswith(k, "lz-scp-pipeline-only|")], "ou-abcd-transitional")
    error_message = "GR-05 must not apply to Sandbox or Transitional (detective only)."
  }
  assert {
    condition = alltrue([for ou in ["ou-abcd-prod", "ou-abcd-nonprod", "ou-abcd-infra", "ou-abcd-security"] :
    contains([for k, a in aws_organizations_policy_attachment.this : a.target_id if startswith(k, "lz-scp-pipeline-only|")], ou)])
    error_message = "GR-05 must apply to every OU outside Sandbox and Transitional."
  }
  # The SCP denies every write unless the caller is a deploy or break-glass role. An SSO user's
  # role (AWSReservedSSO_lz-platform-admin_...) matches none of the writer patterns.
  assert {
    condition = (
      jsondecode(aws_organizations_policy.this["lz-scp-pipeline-only"].content).Statement[0].Effect == "Deny" &&
      contains(jsondecode(aws_organizations_policy.this["lz-scp-pipeline-only"].content).Statement[0].Condition.ArnNotLike["aws:PrincipalARN"], "arn:aws:iam::*:role/*-deploy") &&
      !anytrue([for p in jsondecode(aws_organizations_policy.this["lz-scp-pipeline-only"].content).Statement[0].Condition.ArnNotLike["aws:PrincipalARN"] : strcontains(p, "AWSReservedSSO_lz-platform-admin")])
    )
    error_message = "GR-05 must deny writes by people and allow only deploy and break-glass roles."
  }

  # Every guardrail statement carries its GR ID, and every SCP fits AWS's size limit.
  assert {
    condition     = alltrue([for k, p in aws_organizations_policy.this : length(p.content) <= 5120 if p.type == "SERVICE_CONTROL_POLICY" || p.type == "RESOURCE_CONTROL_POLICY"])
    error_message = "SCPs and RCPs must fit in 5,120 characters."
  }
  assert {
    condition     = length([for k, a in local.attachments : k if a.target == "r-abcd" && startswith(k, "lz-scp-")]) <= 4
    error_message = "The root may hold at most five SCPs, including FullAWSAccess."
  }

  assert {
    condition     = toset([for k, a in aws_organizations_policy_attachment.this : a.target_id if startswith(k, "lz-rcp-log-protection|")]) == toset(["ou-abcd-security"])
    error_message = "GR-06 log bucket protection must be on the Security OU."
  }
  assert {
    condition     = contains(jsondecode(aws_organizations_policy.this["lz-rcp-log-protection"].content).Statement[0].Action, "s3:DeleteObjectVersion") && contains(jsondecode(aws_organizations_policy.this["lz-rcp-log-protection"].content).Statement[0].Resource, "arn:aws:s3:::aws-controltower-logs-*/*")
    error_message = "GR-06 must deny deleting objects from the Control Tower log bucket."
  }

  # Day-one controls are live; phase-two controls start in Policy Staging only (approved services was promoted at step 13).
  assert {
    condition     = toset([for k, a in aws_organizations_policy_attachment.this : a.target_id if startswith(k, "lz-rcp-data-perimeter|")]) == toset(["ou-abcd-staging"])
    error_message = "Phase-two controls must start on Policy Staging."
  }
  assert {
    condition     = strcontains(aws_organizations_policy.this["lz-declarative-ec2"].content, "block_bidirectional")
    error_message = "VPC Block Public Access must be bidirectional (GR-02)."
  }
}

run "findings_from_every_account_reach_security_hub" {
  command = apply
  assert {
    condition     = aws_securityhub_organization_configuration.this.organization_configuration[0].configuration_type == "CENTRAL"
    error_message = "Security Hub must use central configuration."
  }
  assert {
    condition     = aws_securityhub_configuration_policy_association.root.target_id == "r-abcd" && aws_securityhub_configuration_policy.baseline.configuration_policy[0].service_enabled
    error_message = "Security Hub must be on for every account under the root."
  }
  assert {
    condition     = toset(aws_securityhub_aggregator_v2.this.linked_regions) == toset(["ap-southeast-4", "ap-southeast-1"])
    error_message = "Findings from Melbourne and Singapore must aggregate into Sydney."
  }
  assert {
    condition     = alltrue([for c in aws_guardduty_organization_configuration.this : c.auto_enable_organization_members == "ALL"])
    error_message = "GuardDuty must cover every account."
  }
  assert {
    condition     = length(aws_guardduty_organization_configuration_feature.this) == 3 * 6
    error_message = "Every GuardDuty protection plan in every region."
  }
}

run "backups_are_copied_and_locked" {
  command = apply
  assert {
    condition     = alltrue([for l in aws_backup_vault_lock_configuration.central : l.changeable_for_days == 3 && l.max_retention_days >= 2555])
    error_message = "Central vaults must be in compliance-mode Vault Lock for seven years."
  }
  assert {
    condition = alltrue([for p, plan in jsondecode(aws_organizations_policy.backup.content).plans :
    length(plan.rules[keys(plan.rules)[0]].copy_actions) == (p == "lz-tier-critical" ? 3 : 2)])
    error_message = "Every tier copies to the central vault and to Melbourne, and tier-critical to the air-gapped vault too."
  }
  assert {
    condition     = jsondecode(aws_organizations_policy.backup.content).plans["lz-tier-critical"].selections.tags["tier-critical-by-tag"].tag_key["@@assign"] == "backup"
    error_message = "Resources opt in by the backup tag."
  }
  assert {
    condition     = length(aws_kms_replica_key.backup) == 2 && aws_kms_key.backup.multi_region
    error_message = "The backup key must replicate to all three regions."
  }
}

run "airgap_vault_needs_approval_team" {
  command = apply
  assert {
    condition     = aws_cloudcontrolapi_resource.airgap.region == "ap-southeast-4" && jsondecode(aws_cloudcontrolapi_resource.airgap.desired_state).MaxRetentionDays == 2557
    error_message = "The air-gapped vault is in Melbourne and keeps seven years."
  }
  assert {
    condition     = jsondecode(aws_cloudcontrolapi_resource.airgap.desired_state).MpaApprovalTeamArn == var.mpa_approval_team_arn
    error_message = "Recovery from the air-gapped vault needs the multi-party approval team."
  }
  assert {
    condition     = jsondecode(aws_cloudcontrolapi_resource.airgap.desired_state).AccessPolicy.Statement[0].Condition.StringEquals["aws:PrincipalOrgID"] == "o-reef000001"
    error_message = "Only accounts in the organisation can copy into the air-gapped vault."
  }
}

run "airgap_without_team_is_flagged" {
  command = plan
  variables {
    mpa_approval_team_arn = null
  }
  expect_failures = [check.airgap_has_approval_team]
}

run "airgap_team_arn_checked" {
  command = plan
  variables {
    mpa_approval_team_arn = "arn:aws:iam::300000000001:role/not-a-team"
  }
  expect_failures = [var.mpa_approval_team_arn]
}

# Done when (part): an approved model is allowed and a blocked model is refused, by the GR-13 SCP.
run "approved_models_only" {
  command = plan

  variables {
    approved = "arn:aws:bedrock:ap-southeast-2:300000000001:inference-profile/au.anthropic.claude-sonnet-5-5"
    blocked  = "arn:aws:bedrock:ap-southeast-2::foundation-model/deepseek.r1-v1:0"
  }

  assert {
    condition = anytrue([for p in jsondecode(aws_organizations_policy.this["lz-scp-ai"].content).Statement[0].NotResource :
    can(regex("^${replace(replace(p, ".", "\\."), "*", ".*")}$", var.approved))])
    error_message = "An approved model must fall outside the deny."
  }
  assert {
    condition = !anytrue([for p in jsondecode(aws_organizations_policy.this["lz-scp-ai"].content).Statement[0].NotResource :
    can(regex("^${replace(replace(p, ".", "\\."), "*", ".*")}$", var.blocked))])
    error_message = "A model outside the allow-list must be denied."
  }
  assert {
    condition     = jsondecode(aws_organizations_policy.this["lz-scp-ai"].content).Statement[1].Condition.Null["aws:SourceVpce"] == "true"
    error_message = "Bedrock calls that don't come through a VPC endpoint (or an AWS service) must be denied."
  }
  assert {
    condition     = contains([for k, a in local.attachments : a.target if startswith(k, "lz-scp-ai|")], "r-abcd") && contains([for k, a in local.attachments : a.target if startswith(k, "lz-bedrock-policy|")], "r-abcd")
    error_message = "The AI SCP and the org-wide guardrail apply at the root."
  }
}

# Decision aws/0025: exact versions only. Each ARN is matched against the SCP the way IAM reads a wildcard.
run "exact_model_versions" {
  command = plan

  variables {
    allowed = concat(flatten([for m in ["haiku", "sonnet", "opus"] : [
      "arn:aws:bedrock:ap-southeast-2:300000000001:inference-profile/au.anthropic.claude-${m}-5-5",
      "arn:aws:bedrock:ap-southeast-2::foundation-model/anthropic.claude-${m}-5-5",
      "arn:aws:bedrock:ap-southeast-4::foundation-model/anthropic.claude-${m}-5-5",
    ]]), ["arn:aws:bedrock:ap-southeast-2::foundation-model/amazon.titan-embed-text-v2:0"])
    refused = [
      "arn:aws:bedrock:ap-southeast-2::foundation-model/anthropic.claude-sonnet-5",
      "arn:aws:bedrock:ap-southeast-2::foundation-model/anthropic.claude-sonnet-5-6",
      "arn:aws:bedrock:ap-southeast-2::foundation-model/anthropic.claude-haiku-4-5-20251001-v1:0",
      "arn:aws:bedrock:ap-southeast-2:300000000001:inference-profile/au.anthropic.claude-opus-5",
      "arn:aws:bedrock:ap-southeast-2:300000000001:inference-profile/au.amazon.nova-pro-v1:0",
      "arn:aws:bedrock:ap-southeast-2:300000000001:inference-profile/global.anthropic.claude-sonnet-5-5",
      "arn:aws:bedrock:us-east-1::foundation-model/anthropic.claude-sonnet-5-5",
      "arn:aws:bedrock:ap-southeast-2::foundation-model/amazon.titan-embed-text-v1",
      "arn:aws:bedrock:ap-southeast-2::foundation-model/amazon.titan-embed-image-v1",
    ]
  }

  assert {
    condition = alltrue([for arn in var.allowed : anytrue([
      for p in jsondecode(aws_organizations_policy.this["lz-scp-ai"].content).Statement[0].NotResource :
    can(regex("^${replace(replace(p, ".", "\\."), "*", ".*")}$", arn))])])
    error_message = "Haiku, Sonnet and Opus 5.5 in Sydney and Melbourne, and Titan Text Embeddings V2 in Sydney, must be approved."
  }
  assert {
    condition = !anytrue(flatten([for arn in var.refused : [
      for p in jsondecode(aws_organizations_policy.this["lz-scp-ai"].content).Statement[0].NotResource :
    can(regex("^${replace(replace(p, ".", "\\."), "*", ".*")}$", arn))]]))
    error_message = "Any other model, version, routing or region must be refused."
  }
  assert {
    condition     = length(aws_organizations_policy.this["lz-scp-ai"].content) <= 5120
    error_message = "The AI SCP must fit the 5,120-character limit."
  }
}

run "wildcard_model_refused" {
  command = plan
  variables {
    approved_model_arns = ["arn:aws:bedrock:ap-southeast-2::foundation-model/anthropic.claude-*"]
  }
  expect_failures = [var.approved_model_arns]
}

# Decision aws/0023: the Opus judge online evaluation calls is approved, and only evaluation roles skip the endpoint rule.
run "evaluation_judges" {
  command = plan

  variables {
    judge_profile = "arn:aws:bedrock:ap-southeast-2:300000000001:inference-profile/au.anthropic.claude-opus-5-5"
    judge_models  = ["arn:aws:bedrock:ap-southeast-2::foundation-model/anthropic.claude-opus-5-5", "arn:aws:bedrock:ap-southeast-4::foundation-model/anthropic.claude-opus-5-5"]
  }

  assert {
    condition = alltrue([for arn in concat([var.judge_profile], var.judge_models) : anytrue([
      for p in jsondecode(aws_organizations_policy.this["lz-scp-ai"].content).Statement[0].NotResource :
    can(regex("^${replace(replace(p, ".", "\\."), "*", ".*")}$", arn))])])
    error_message = "The Opus judge's profile and the models it routes to in Sydney and Melbourne must be approved."
  }
  assert {
    condition     = jsondecode(aws_organizations_policy.this["lz-scp-ai"].content).Statement[1].Condition.ArnNotLike["aws:PrincipalARN"] == ["arn:aws:iam::*:role/*-evaluations"]
    error_message = "Only <app>-<env>-evaluations roles may call a model without a VPC endpoint, for AgentCore Evaluations."
  }
  assert {
    condition = !anytrue([for p in jsondecode(aws_organizations_policy.this["lz-scp-ai"].content).Statement[1].Condition.ArnNotLike["aws:PrincipalARN"] :
    can(regex("^${replace(replace(p, ".", "\\."), "*", ".*")}$", "arn:aws:iam::300000000001:role/amla-prod-agent-triage"))])
    error_message = "Agent roles still call models only through the VPC endpoint."
  }
}

run "ai_kill_switch" {
  command = plan
  variables {
    ai_suspended_accounts = ["300000000001"]
  }
  assert {
    condition     = [for k, a in local.attachments : a.target if startswith(k, "lz-scp-ai-kill-switch|")] == ["300000000001"]
    error_message = "The kill switch attaches only to suspended accounts."
  }
  assert {
    condition     = contains(jsondecode(aws_organizations_policy.this["lz-scp-ai-kill-switch"].content).Statement[0].Action, "bedrock-agentcore:InvokeAgentRuntime")
    error_message = "The kill switch must stop agent runtimes as well as model calls."
  }
}

run "budget_role_and_services" {
  command = plan
  assert {
    condition     = jsondecode(aws_iam_role.budget_action.assume_role_policy).Statement[0].Principal.Service == "budgets.amazonaws.com" && can(jsondecode(aws_iam_role.budget_action.assume_role_policy).Statement[0].Condition.StringEquals["aws:SourceAccount"])
    error_message = "Only AWS Budgets, acting for this account, can attach the kill switch at a budget's limit."
  }
  assert {
    condition     = length(setsubtract(["cognito-idp", "dsql", "textract", "s3vectors"], var.approved_services)) == 0
    error_message = "GR-11 allows what the ai-agent blueprint's boundary allows."
  }
}

run "ai_kill_switch_takes_account_ids_only" {
  command = plan
  variables {
    ai_suspended_accounts = ["amla-prod"]
  }
  expect_failures = [var.ai_suspended_accounts]
}

# Step 12 done when: an instance can be reached without SSH, and an audit evidence report runs.
run "operations" {
  command = plan

  assert {
    condition     = contains([for d in aws_ssmquicksetup_configuration_manager.host_management.configuration_definition : d.type], "AWSQuickSetupType-DHMC")
    error_message = "Default Host Management must give every instance Session Manager access, with no SSH."
  }
  assert {
    condition     = !strcontains([for d in aws_ssmquicksetup_configuration_manager.host_management.configuration_definition : d.parameters.TargetOrganizationalUnits][0], "ou-abcd-suspended")
    error_message = "Suspended accounts are left out of host management."
  }
  assert {
    condition     = length(aws_auditmanager_assessment.reef) == 0 && length(aws_auditmanager_control.this) == 0 && length(aws_s3_bucket.evidence) == 0
    error_message = "Audit Manager is closed to new accounts, so it and its report bucket are off by default."
  }
  assert {
    condition     = aws_s3_bucket_object_lock_configuration.forensics.rule[0].default_retention[0].years == 7
    error_message = "Incident evidence is kept seven years."
  }
}

# Step 13 done when (part): an unapproved service is refused.
run "existing_audit_manager" {
  command = plan
  variables {
    audit_manager = true
  }
  assert {
    condition     = aws_auditmanager_assessment_report.monthly[0].name == "lz-evidence-report" && length(aws_auditmanager_control.this) == 6
    error_message = "The evidence report must run against the CPS 234 and ASD Essentials controls."
  }
}

run "unapproved_service_refused" {
  command = plan

  assert {
    condition     = !contains([for a in jsondecode(aws_organizations_policy.this["lz-scp-approved-services"].content).Statement[0].NotAction : a], "lightsail:*")
    error_message = "A service that hasn't been risk-assessed must fall inside the deny."
  }
  assert {
    condition     = contains([for a in jsondecode(aws_organizations_policy.this["lz-scp-approved-services"].content).Statement[0].NotAction : a], "bedrock:*")
    error_message = "Approved services must stay allowed."
  }
  assert {
    condition     = contains([for k, a in local.attachments : a.target if startswith(k, "lz-scp-approved-services|")], "r-abcd")
    error_message = "The allow-list applies org-wide."
  }
}

# Step 15 done when (part): every required capability is connected through an identity in this repo.
run "tool_connectors" {
  command = plan
  assert {
    condition     = length(output.tool_connectors.roles) == 11 && contains(keys(output.tool_connectors.agents), "cortex-xdr")
    error_message = "Every tool in the catalogue has a vendor-trusted role in every account, and every server gets the EDR agent."
  }
}

# Use of the break-glass role in any account reaches the security team, in every region.
run "break_glass_alarms" {
  command = apply

  assert {
    condition     = toset(keys(aws_cloudwatch_event_bus.break_glass)) == toset(var.regions) && alltrue([for b in aws_cloudwatch_event_bus.break_glass : b.name == "break-glass"])
    error_message = "Every region needs the bus that modules/aws/break-glass forwards to."
  }
  assert {
    condition     = alltrue([for p in aws_cloudwatch_event_bus_policy.break_glass : jsondecode(p.policy).Statement[0].Condition.StringEquals["aws:PrincipalOrgID"] == "o-reef000001"])
    error_message = "Only the group's organisation can send events to the bus."
  }
  assert {
    condition     = alltrue([for k in aws_kms_key.break_glass : jsondecode(k.policy).Statement[1].Principal.Service == "events.amazonaws.com"]) && length(aws_sns_topic_subscription.break_glass) == length(var.regions)
    error_message = "EventBridge must be able to publish each alarm, and each topic must reach the security team."
  }
  assert {
    condition     = one(aws_s3_bucket_server_side_encryption_configuration.forensics.rule).apply_server_side_encryption_by_default[0].sse_algorithm == "aws:kms"
    error_message = "Incident evidence is encrypted with the group's key (GR-04)."
  }
}

# Clean recovery: restores land in an isolated Melbourne account, copied only from the central vault.
run "clean_recovery_isolated" {
  command = apply
  assert {
    condition     = aws_organizations_policy_attachment.this["lz-scp-recovery-isolation|recovery"].target_id == "200000000006"
    error_message = "The isolation SCP must sit on sec-recovery."
  }
  assert {
    condition = alltrue([for a in [
      "ec2:CreateVpcPeeringConnection", "ec2:AcceptVpcPeeringConnection",
      "ec2:CreateTransitGatewayVpcAttachment", "ec2:CreateTransitGatewayPeeringAttachment",
      "ec2:CreateVpnConnection", "ec2:CreateVpnGateway", "ec2:CreateCustomerGateway", "ec2:CreateClientVpnEndpoint",
      "directconnect:*", "networkmanager:CreateVpcAttachment", "ram:AcceptResourceShareInvitation",
      "ec2:CreateInternetGateway", "ec2:AttachInternetGateway", "ec2:CreateEgressOnlyInternetGateway",
    ] : contains(flatten([for st in jsondecode(aws_organizations_policy.this["lz-scp-recovery-isolation"].content).Statement : st.Action if st.Effect == "Deny"]), a)])
    error_message = "sec-recovery can't peer, attach to a transit gateway or Cloud WAN, run a VPN or Direct Connect, accept shared networks or reach the internet."
  }
  assert {
    condition     = alltrue([for st in jsondecode(aws_organizations_policy.this["lz-scp-recovery-isolation"].content).Statement : st.Resource == "*" && !can(st.Condition)])
    error_message = "No role is exempt from the recovery isolation, break-glass included: lifting it is a reviewed SCP change."
  }
  assert {
    condition     = jsondecode(aws_backup_vault_policy.recovery.policy).Statement[0].Principal.AWS == "arn:aws:iam::200000000003:root" && length(jsondecode(aws_backup_vault_policy.recovery.policy).Statement) == 1 && jsondecode(aws_backup_vault_policy.recovery.policy).Statement[0].Action == "backup:CopyIntoBackupVault"
    error_message = "The recovery vault takes copies from the central vault account only."
  }
  assert {
    condition     = aws_backup_vault.recovery.region == "ap-southeast-4" && aws_kms_key.recovery.region == "ap-southeast-4" && aws_backup_vault_policy.recovery.region == "ap-southeast-4"
    error_message = "Clean restores land in Melbourne."
  }
  assert {
    condition     = jsondecode(aws_iam_role.recovery_restore.assume_role_policy).Statement[0].Principal == { Service = "backup.amazonaws.com" } && endswith(aws_iam_role_policy_attachment.recovery_restore.policy_arn, ":iam::aws:policy/service-role/AWSBackupServiceRolePolicyForRestores")
    error_message = "AWS Backup needs a restore role in sec-recovery, and only AWS Backup may assume it."
  }
}

# GR-12 per company: a travel role is refused by a group bucket, while the group's own accounts and the platform get through.
run "company_perimeter" {
  command = apply
  variables {
    enforce_company_perimeter = true
  }
  override_data {
    target = data.aws_organizations_organization.this
    values = {
      arn               = "arn:aws:organizations::111111111111:organization/o-reef000001"
      master_account_id = "111111111111"
      accounts = [
        { name = "amla-prod", id = "300000000001" },
        { name = "amla-dev", id = "300000000002" },
        { name = "tcla-prod", id = "300000000011" },
      ]
    }
  }
  assert {
    condition = (
      jsondecode(aws_organizations_policy.this["lz-rcp-perimeter-bank"].content).Statement[0].Effect == "Deny" &&
      contains(jsondecode(aws_organizations_policy.this["lz-rcp-perimeter-bank"].content).Statement[0].Action, "s3:*") &&
      !contains(jsondecode(aws_organizations_policy.this["lz-rcp-perimeter-bank"].content).Statement[0].Condition.StringNotEqualsIfExists["aws:PrincipalAccount"], "300000000011")
    )
    error_message = "A role from another company must be refused by a group bucket."
  }
  assert {
    condition = alltrue([
      for id in ["300000000001", "300000000002", "200000000001", "111111111111"] :
      contains(jsondecode(aws_organizations_policy.this["lz-rcp-perimeter-bank"].content).Statement[0].Condition.StringNotEqualsIfExists["aws:PrincipalAccount"], id)
    ])
    error_message = "The company's own accounts and the platform accounts must stay trusted."
  }
  assert {
    condition = (
      aws_organizations_policy_attachment.this["lz-rcp-perimeter-bank|amla-prod"].target_id == "300000000001" &&
      aws_organizations_policy_attachment.this["lz-rcp-perimeter-travel|tcla-prod"].target_id == "300000000011" &&
      !contains(keys(aws_organizations_policy_attachment.this), "lz-rcp-perimeter-bank|tcla-prod")
    )
    error_message = "Each perimeter attaches only to its own company's Restricted accounts."
  }
}

run "company_perimeter_starts_unattached" {
  command = plan
  override_data {
    target = data.aws_organizations_organization.this
    values = { arn = "arn:aws:organizations::111111111111:organization/o-reef000001", master_account_id = "111111111111", accounts = [{ name = "amla-prod", id = "300000000001" }] }
  }
  assert {
    condition     = length([for k in keys(aws_organizations_policy_attachment.this) : k if startswith(k, "lz-rcp-perimeter-")]) == 0
    error_message = "The company perimeter must wait for enforce_company_perimeter."
  }
}

run "guardduty_findings_reach_the_log_archive_for_sentinel" {
  command = plan
  variables {
    guardduty_export = true
  }
  override_data {
    target = data.terraform_remote_state.logging
    values = {
      outputs = {
        log_bucket_name = "lz-log-archive-syd-200000000001"
        log_kms_key_arn = "arn:aws:kms:ap-southeast-2:200000000001:key/00000000-0000-0000-0000-0000000010a1"
      }
    }
  }
  assert {
    condition     = toset(keys(aws_guardduty_publishing_destination.log_archive)) == toset(var.regions)
    error_message = "Every region's detector must export its findings."
  }
  assert {
    condition     = local.archive_folders["ap-southeast-1"] == "sydney"
    error_message = "Singapore's findings go to Sydney's archive: it has none of its own (decision 0084)."
  }
  assert {
    condition     = alltrue([for d in aws_guardduty_publishing_destination.log_archive : d.destination_arn == "arn:aws:s3:::lz-log-archive-syd-200000000001/guardduty" && d.kms_key_arn == "arn:aws:kms:ap-southeast-2:200000000001:key/00000000-0000-0000-0000-0000000010a1"])
    error_message = "Findings go under guardduty/ in the log archive, encrypted with the archive key, where Sentinel's queue is notified."
  }
}

run "guardduty_export_off_by_default" {
  command = plan
  assert {
    condition     = length(aws_guardduty_publishing_destination.log_archive) == 0
    error_message = "GuardDuty export waits for guardduty_export."
  }
}

# Chain of custody (issue 223): an ECC signing key only the forensics group can sign with, and a trail of every evidence read.
run "evidence_custody" {
  command = plan

  assert {
    condition     = aws_kms_key.custody.key_usage == "SIGN_VERIFY" && aws_kms_key.custody.customer_master_key_spec == "ECC_NIST_P256"
    error_message = "Manifests are signed with an asymmetric ECC P-256 key."
  }
  assert {
    condition = jsonencode({ for s in jsondecode(aws_kms_key.custody.policy).Statement : s.Sid => s }["NobodyElseSigns"]) == jsonencode({
      Sid       = "NobodyElseSigns", Effect = "Deny", Principal = { AWS = "*" }, Action = "kms:Sign", Resource = "*"
      Condition = { ArnNotLike = { "aws:PrincipalArn" = ["arn:aws:iam::*:role/aws-reserved/sso.amazonaws.com/*/AWSReservedSSO_lz-security_*"] } }
    })
    error_message = "Everyone outside the forensics group is denied kms:Sign, whatever their IAM policies say."
  }
  assert {
    condition = jsonencode({ for s in jsondecode(aws_kms_key.custody.policy).Statement : s.Sid => s }["ForensicsSignAndVerify"].Condition) == jsonencode({
      ArnLike = { "aws:PrincipalArn" = ["arn:aws:iam::*:role/aws-reserved/sso.amazonaws.com/*/AWSReservedSSO_lz-security_*"] }
    })
    error_message = "The forensics group (SecOps through lz-security) signs and verifies."
  }
  assert {
    condition = (jsonencode({ for f in one(aws_cloudtrail.evidence_reads.advanced_event_selector).field_selector : f.field => coalesce(f.equals, f.starts_with) }) == jsonencode({
      "eventCategory"  = ["Data"]
      "readOnly"       = ["true"]
      "resources.ARN"  = ["arn:aws:s3:::lz-forensics-200000000005/"]
      "resources.type" = ["AWS::S3::Object"]
    }) && aws_cloudtrail.evidence_reads.enable_log_file_validation)
    error_message = "A validated trail records every read of the evidence bucket, and only that bucket."
  }
  assert {
    condition     = one(aws_s3_bucket_notification.evidence_reads.queue).filter_prefix == "AWSLogs/"
    error_message = "New trail files reach Sentinel's AWS S3 connector through the queue."
  }
}

run "forensics_principals_never_deploy_roles" {
  command = plan
  variables {
    forensics_principals = ["arn:aws:iam::*:role/team-deploy"]
  }
  expect_failures = [var.forensics_principals]
}
