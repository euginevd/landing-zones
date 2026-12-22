# Clean recovery (docs/runbooks/clean-recovery.md): sec-recovery restores in Melbourne with no network path to the group.
locals {
  recovery_project = module.config.project_ids.recovery
  recovery_isolation = [
    "compute.restrictSharedVpcHostProjects",
    "compute.restrictVpcPeering",
    "compute.restrictVpnPeerIPs",
    "compute.restrictDedicatedInterconnectUsage",
    "compute.restrictPartnerInterconnectUsage",
  ]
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
    principals = ["group:${var.recovery_group}"]
  }
  privileged_access {
    gcp_iam_access {
      resource      = "//cloudresourcemanager.googleapis.com/projects/${local.recovery_project}"
      resource_type = "cloudresourcemanager.googleapis.com/Project"
      dynamic "role_bindings" {
        for_each = ["roles/backupdr.restoreUser", "roles/compute.instanceAdmin.v1", "roles/storage.admin"]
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
          principals = ["group:cld-pim-approvers@${module.config.domain}"]
        }
      }
    }
  }
}
