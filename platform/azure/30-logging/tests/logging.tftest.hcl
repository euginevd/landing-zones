mock_provider "azurerm" {
  source = "../../../tests/modules/mocks/azurerm"
}
mock_provider "azurerm" {
  alias  = "security"
  source = "../../../tests/modules/mocks/azurerm"
}

override_data {
  target = data.terraform_remote_state.identity
  values = {
    outputs = { break_glass_object_ids = ["00000000-0000-0000-0000-000000000021", "00000000-0000-0000-0000-000000000022"] }
  }
}

run "logging" {
  command = apply

  assert {
    condition     = !output.protection.ops_local_auth && !output.protection.sentinel_local_auth
    error_message = "Workspaces take Entra-authenticated ingestion only."
  }
  assert {
    condition     = output.protection.archive_immutable == "Locked" && output.protection.archive_days >= 2557
    error_message = "The archive must be locked immutable for seven years."
  }
  assert {
    condition     = alltrue([for l in output.protection.locks : l == "CanNotDelete"])
    error_message = "Log stores can't be deleted (GR-06)."
  }
  assert {
    condition     = contains(output.protection.entra_categories, "SignInLogs") && contains(output.protection.entra_categories, "AuditLogs")
    error_message = "Entra sign-in and audit logs must reach Sentinel and the archive."
  }
  assert {
    condition     = length(output.protection.activity_targets) == 8
    error_message = "Every platform subscription sends activity logs."
  }
  assert {
    condition     = alltrue([for w in output.protection.activity_workspace : w == output.sentinel_workspace_id]) && length(output.protection.activity_workspace) == 1 && contains(output.protection.archive_export, "AzureActivity")
    error_message = "Activity logs go to Sentinel, and Sentinel exports them to the seven-year archive."
  }
  assert {
    condition     = strcontains(output.protection.break_glass_query, "00000000-0000-0000-0000-000000000022")
    error_message = "The break-glass alert must watch both accounts."
  }
}
