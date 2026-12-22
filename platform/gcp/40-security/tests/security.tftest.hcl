mock_provider "google" {
  source = "../../../tests/modules/mocks/google"
}

override_data {
  target = data.terraform_remote_state.bootstrap
  values = { outputs = { service_accounts = { deploy = { member = "serviceAccount:sa-lz-deploy@reef-sec-tf-seed.iam.gserviceaccount.com" } } } }
}

override_data {
  target = data.terraform_remote_state.identity
  values = { outputs = { break_glass_accounts = ["bg-01@reef.example.com", "bg-02@reef.example.com"] } }
}

override_data {
  target = data.terraform_remote_state.org
  values = { outputs = { folders = {
    bootstrap      = "folders/200000000000", common = "folders/200000000001", network = "folders/200000000002", production = "folders/200000000003",
    nonproduction  = "folders/200000000004", development = "folders/200000000005", sandbox = "folders/200000000006",
    policy_staging = "folders/200000000007", transitional = "folders/200000000008", decommissioned = "folders/200000000009"
    }
    projects = {
      ai_platform      = { id = "reef-infra-ai-platform", number = "300000000006", folder = "common" }
      security_tooling = { id = "reef-sec-security-tooling", number = "300000000003", folder = "common" }
      shared_services  = { id = "reef-infra-shared-services", number = "300000000007", folder = "common" }
      network          = { id = "reef-infra-network", number = "300000000008", folder = "network" }
    }
  } }
}

# Step 5 done when: a person can't change a resource outside Sandbox (SCC sees every project from org activation).
run "security" {
  command = apply
  assert {
    condition     = contains(output.perimeter.services, "aiplatform.googleapis.com") && endswith(output.perimeter.name, "/servicePerimeters/lz_customer_data")
    error_message = "Models and customer data sit inside a VPC Service Controls perimeter."
  }
  assert {
    condition     = !contains(output.pipeline_only.folders, "sandbox") && contains(output.pipeline_only.folders, "production") && length(output.pipeline_only.folders) == 9
    error_message = "GR-05 covers every folder but Sandbox."
  }
  assert {
    condition     = contains(output.pipeline_only.exceptions, "principal://iam.googleapis.com/projects/-/serviceAccounts/sa-lz-deploy@reef-sec-tf-seed.iam.gserviceaccount.com") && length(output.pipeline_only.exceptions) == 4
    error_message = "Only the deploy service accounts and break-glass are exempt."
  }
  assert {
    condition     = output.org_policies["org/gcp.resourceLocations"].gr == "GR-01" && output.org_policies["production/gcp.resourceLocations"].gr == "GR-08"
    error_message = "Regions at the org, Australia only on Production."
  }
  assert {
    condition     = !output.org_policies["org/iam.managed.disableServiceAccountKeyCreation"].dry_run && output.org_policies["org/compute.vmExternalIpAccess"].stage == "live"
    error_message = "Day-one guardrails are enforced at the org."
  }
  assert {
    condition     = output.org_policies["org/compute.disableVpcExternalIpv6"].gr == "GR-02" && output.org_policies["org/compute.disableVpcExternalIpv6"].stage == "live"
    error_message = "GR-02 must block external IPv6 too, or IPv6 bypasses the IPv4 rule."
  }
  assert {
    condition = (!output.org_policies["policy_staging/gcp.restrictServiceUsage"].dry_run && output.org_policies["org/gcp.restrictServiceUsage"].dry_run
    && length(google_org_policy_policy.guardrail["org/gcp.restrictServiceUsage"].spec) == 0 && length(google_org_policy_policy.guardrail["org/gcp.restrictTLSVersion"].dry_run_spec) == 1)
    error_message = "GR-10 and GR-11 cover the organisation from day one in dry run, and are enforced on Policy Staging until promoted."
  }
  assert {
    condition     = one(google_org_policy_policy.guardrail["org/iam.allowedPolicyMemberDomains"].spec[0].rules[0].values).allowed_values[0] == "is:C00reef01"
    error_message = "Only the group's Cloud Identity customer can be granted roles."
  }
  assert {
    condition     = output.central_backup.vault.location == "australia-southeast2" && length(output.central_backup.plans) == 3
    error_message = "Platform backups go to the central vault in Melbourne, by tier."
  }
  assert {
    condition = (contains(google_iam_deny_policy.backup_vault.rules[0].deny_rule[0].denied_permissions, "backupdr.googleapis.com/bvbackups.restore")
      && contains(google_iam_deny_policy.backup_vault.rules[0].deny_rule[0].exception_principals, "principalSet://goog/group/cld-backup-admins@reef.example.com")
    && length(google_iam_deny_policy.backup_vault.rules[0].deny_rule[0].exception_principals) == 2 + length(data.terraform_remote_state.identity.outputs.break_glass_accounts))
    error_message = "Only the backup admin group, the deploy service account and break-glass can restore from or weaken the central vault."
  }
  assert {
    condition     = alltrue([for k, gr in output.custom_constraints : startswith(gr, "GR-")])
    error_message = "Every custom constraint carries its GR ID."
  }
}

run "dry_run_first" {
  command = plan
  variables {
    guardrail_stages = { "GR-01" = "live", "GR-02" = "live", "GR-03" = "live", "GR-04" = "live", "GR-08" = "live", "GR-09" = "live", "GR-10" = "canary-audit", "GR-11" = "canary", "GR-13" = "live", "BASE" = "live" }
  }
  assert {
    condition     = output.org_policies["policy_staging/gcp.restrictTLSVersion"].dry_run && length(google_org_policy_policy.guardrail["policy_staging/gcp.restrictTLSVersion"].spec) == 0
    error_message = "A new guardrail starts in dry-run on Policy Staging."
  }
}

# Step 12 done when: patch status shows for every server, and a platform fault raises an alert.
run "operations" {
  command = apply
  assert {
    condition     = length(output.operations.ops_agent_folders) == 7 && contains(output.operations.ops_agent_folders, "folders/200000000006")
    error_message = "The Ops Agent and OS inventory reach every folder with servers, Sandbox included."
  }
  assert {
    condition     = alltrue([for k, n in output.operations.alerts : n == 2]) && contains(keys(output.operations.alerts), "interconnect-down")
    error_message = "Each platform fault alerts the platform team and Datadog."
  }
  assert {
    condition     = contains(output.operations.budgets, "cc-1000")
    error_message = "Every cost centre has a budget."
  }
}

# Customer data in the wrong place is found, in both Australian regions.
run "sensitive_data_discovery" {
  command = apply
  assert {
    condition = (output.discovery.regions == { sydney = "australia-southeast1", melbourne = "australia-southeast2" }
    && alltrue([for d in google_data_loss_prevention_discovery_config.group : d.status == "RUNNING" && length(d.targets) == 2 && length(d.actions) == 1]))
    error_message = "Buckets and BigQuery tables must be profiled in Sydney and Melbourne, with results in Security Command Center."
  }
}

# Step 13 done when (part): key custody and evidence.
run "reef_controls" {
  command = apply
  assert {
    condition     = alltrue([for k in values(output.reef_controls.restricted_keys) : k.protection == "EXTERNAL_VPC"]) && contains(output.reef_controls.autokey_folders, "production")
    error_message = "Restricted data uses Thales-held keys; everything else gets CMEK by Autokey."
  }
  # Revoking one company's crypto space leaves the others working, because none is shared.
  assert {
    condition     = length(output.reef_controls.restricted_keys) == 3 && length(distinct([for k in values(output.reef_controls.restricted_keys) : k.crypto_space])) == 3
    error_message = "Every company needs its own crypto space and key."
  }
  assert {
    condition     = output.reef_controls.evidence_locked && output.reef_controls.evidence_days == 2557
    error_message = "Forensic evidence is locked for seven years."
  }
  assert {
    condition     = output.reef_controls.custody_key == { purpose = "ASYMMETRIC_SIGN", algorithm = "EC_SIGN_P256_SHA256", protection = "HSM" }
    error_message = "Evidence manifests are signed with an HSM-backed asymmetric P-256 key."
  }
  assert {
    condition     = output.reef_controls.custody_signers == { role = "roles/cloudkms.signerVerifier", members = toset(["group:cld-security@reef.example.com"]) }
    error_message = "Only the forensics group (cld-security) may sign, set authoritatively on the key."
  }
}

# Step 13 done when (part): an unapproved service is refused.
run "unapproved_service_refused" {
  command = plan
  variables {
    guardrail_stages = { "GR-11" = "live" }
  }
  assert {
    condition     = output.org_policies["org/gcp.restrictServiceUsage"].stage == "live" && !contains(local.policies["org/gcp.restrictServiceUsage"].allow, "notebooks.googleapis.com")
    error_message = "Once live, GR-11 allows only risk-assessed services across the organisation."
  }
}

# Step 15 done when (part): every required capability is connected through an identity in this repo.
run "tool_connectors" {
  command = plan
  assert {
    condition     = length(output.tool_connectors.grants) == 9 && contains(output.tool_connectors.agents, "qualys-agent")
    error_message = "Every tool connects at the organisation (Datadog and Venafi are in operations.tf), and every server gets the agents."
  }
}

# Clean recovery: sec-recovery can't join or peer with any network or reach the internet, access comes through PAM
# with an approver, and only a backup admin restores into it from the central vault in Melbourne.
run "clean_recovery_isolated" {
  command = plan
  assert {
    condition = alltrue([for c in [
      "compute.restrictSharedVpcHostProjects", "compute.restrictVpcPeering", "compute.restrictVpnPeerIPs",
      "compute.restrictDedicatedInterconnectUsage", "compute.restrictPartnerInterconnectUsage",
      "compute.vmExternalIpAccess", "compute.restrictCloudNATUsage",
    ] : google_org_policy_policy.recovery_isolation[c].parent == "projects/reef-sec-recovery" && google_org_policy_policy.recovery_isolation[c].spec[0].rules[0].deny_all == "TRUE"])
    error_message = "sec-recovery refuses Shared VPC, peering, VPN, Interconnect, external IPs and Cloud NAT."
  }
  assert {
    condition = (one(google_privileged_access_manager_entitlement.recovery.eligible_users).principals == toset(["group:cld-recovery@reef.example.com", "group:cld-backup-admins@reef.example.com"])
      && google_privileged_access_manager_entitlement.recovery.privileged_access[0].gcp_iam_access[0].resource == "//cloudresourcemanager.googleapis.com/projects/reef-sec-recovery"
    && google_privileged_access_manager_entitlement.recovery.approval_workflow[0].manual_approvals[0].steps[0].approvals_needed == 1)
    error_message = "Only the recovery and backup admin groups, approved through PAM, work in sec-recovery."
  }
  assert {
    condition     = toset([for b in google_privileged_access_manager_entitlement.recovery.privileged_access[0].gcp_iam_access[0].role_bindings : b.role]) == toset(["roles/backupdr.restoreUser", "roles/compute.viewer", "roles/compute.instanceAdmin.v1", "roles/storage.admin"])
    error_message = "A restore into sec-recovery needs Restore User and Compute Viewer there, and nothing beyond the working roles."
  }
  assert {
    condition = (one(google_privileged_access_manager_entitlement.recovery_restore.eligible_users).principals == toset(["group:cld-backup-admins@reef.example.com"])
      && google_privileged_access_manager_entitlement.recovery_restore.parent == "projects/reef-infra-shared-services"
      && [for b in google_privileged_access_manager_entitlement.recovery_restore.privileged_access[0].gcp_iam_access[0].role_bindings : b.role] == ["roles/backupdr.restoreUser"]
    && length(google_privileged_access_manager_entitlement.recovery_restore.approval_workflow[0].manual_approvals[0].steps) == 1)
    error_message = "Only backup admins, approved through PAM, get Restore User on the central vault project."
  }
  assert {
    condition     = google_project_iam_member.recovery_vault_agent.project == "reef-sec-recovery" && google_project_iam_member.recovery_vault_agent.role == "roles/backupdr.computeEngineOperator"
    error_message = "The central vault's service agent needs Compute Engine Operator in sec-recovery to create the restored instance."
  }
  assert {
    condition     = module.central_backup.vault.location == "australia-southeast2"
    error_message = "Restores come from the central vault in Melbourne."
  }
}
