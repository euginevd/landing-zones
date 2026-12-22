# Clean recovery (docs/runbooks/clean-recovery.md, decision 0078): sec-recovery restores in Melbourne with no network path to the group.
locals {
  recovery_project = module.config.project_ids.recovery
  recovery_isolation = [
    "compute.restrictSharedVpcHostProjects",
    "compute.restrictVpcPeering",
    "compute.restrictVpnPeerIPs",
    "compute.restrictDedicatedInterconnectUsage",
    "compute.restrictPartnerInterconnectUsage",
    "compute.vmExternalIpAccess",
    "compute.restrictCloudNATUsage",
  ]
  pam_approval = "group:cld-pim-approvers@${module.config.domain}"
}

resource "google_org_policy_policy" "recovery_isolation" {
  for_each = toset(local.recovery_isolation)
  name     = "projects/${local.recovery_project}/policies/${each.value}"
  parent   = "projects/${local.recovery_project}"
  spec {
    rules {
      deny_all = "TRUE"
    }
  }
}

resource "google_privileged_access_manager_entitlement" "recovery" {
  entitlement_id       = "lz-clean-recovery"
  parent               = "projects/${local.recovery_project}"
  location             = "global"
  max_request_duration = "28800s"
  eligible_users {
    principals = ["group:${var.recovery_group}", "group:${var.backup_admin_group}"]
  }
  privileged_access {
    gcp_iam_access {
      resource      = "//cloudresourcemanager.googleapis.com/projects/${local.recovery_project}"
      resource_type = "cloudresourcemanager.googleapis.com/Project"
      dynamic "role_bindings" {
        for_each = ["roles/backupdr.restoreUser", "roles/compute.viewer", "roles/compute.instanceAdmin.v1", "roles/storage.admin"]
        content {
          role = role_bindings.value
        }
      }
    }
  }
  requester_justification_config {
    unstructured {}
  }
  approval_workflow {
    manual_approvals {
      require_approver_justification = true
      steps {
        approvals_needed = 1
        approvers {
          principals = [local.pam_approval]
        }
      }
    }
  }
}

# A restore from the central vault is run by a backup admin, the only group GR-14 lets restore from it:
# Restore User on the vault project, just in time.
resource "google_privileged_access_manager_entitlement" "recovery_restore" {
  entitlement_id       = "lz-clean-recovery-restore"
  parent               = "projects/${module.config.project_ids.shared_services}"
  location             = "global"
  max_request_duration = "28800s"
  eligible_users {
    principals = ["group:${var.backup_admin_group}"]
  }
  privileged_access {
    gcp_iam_access {
      resource      = "//cloudresourcemanager.googleapis.com/projects/${module.config.project_ids.shared_services}"
      resource_type = "cloudresourcemanager.googleapis.com/Project"
      role_bindings {
        role = "roles/backupdr.restoreUser"
      }
    }
  }
  requester_justification_config {
    unstructured {}
  }
  approval_workflow {
    manual_approvals {
      require_approver_justification = true
      steps {
        approvals_needed = 1
        approvers {
          principals = [local.pam_approval]
        }
      }
    }
  }
}

# The vault's service agent creates the restored instance in sec-recovery.
resource "google_project_iam_member" "recovery_vault_agent" {
  project = local.recovery_project
  role    = "roles/backupdr.computeEngineOperator"
  member  = "serviceAccount:${module.central_backup.vault.service_account}"
}
