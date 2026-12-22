mock_provider "azurerm" {
  source = "../../../tests/modules/mocks/azurerm"
}

variables {
  platform_admin_group_object_id = "00000000-0000-0000-0000-000000000041"
}

run "bootstrap" {
  command = apply

  assert {
    condition     = output.state_backend.storage_account_name == "reeflztfstatesyd" && output.state_backend.use_oidc
    error_message = "State backend must be the shared account, signed in with OIDC."
  }
  assert {
    condition     = output.state_protection.versioning && output.state_protection.cmk && !output.state_protection.shared_key
    error_message = "State must be versioned, CMK-encrypted and Entra-only."
  }

  # Both identities trust this repo only, with no secrets; plan is read-only.
  assert {
    condition = alltrue([for s in concat(output.plan_identity.subjects, output.deploy_identity.subjects) :
    startswith(s, "repo:euginevd/landing-zones:")])
    error_message = "Pipeline identities must trust this repo only."
  }
  assert {
    condition     = output.plan_identity.roles.tenant == "Reader" && output.deploy_identity.roles.tenant == "Contributor" && output.deploy_identity.roles.tenant_policy == "Resource Policy Contributor"
    error_message = "Plan must be Reader; deploy gets Contributor and Resource Policy Contributor at the tenant root."
  }

  # #220: the deploy identity never holds or grants Owner, User Access Administrator or an unconditioned admin role.
  assert {
    condition     = length(setintersection(values(output.deploy_identity.roles), ["Owner", "User Access Administrator"])) == 0
    error_message = "The deploy identity must not hold Owner or User Access Administrator."
  }
  assert {
    condition = (length(setintersection(values(output.deploy_grantable_roles), [
      "8e3af657-a8ff-443c-a75c-2fe8c4bcb635", # Owner
      "18d7d88d-d35e-4fb5-a5c3-7773c20a72d9", # User Access Administrator
    ])) == 0 && !contains(keys(output.deploy_grantable_roles), "Owner"))
    error_message = "The deploy identity must never be able to grant Owner or User Access Administrator."
  }
  assert {
    condition = (module.deploy.role_assignment_conditions.tenant_rbac != null
      && strcontains(module.deploy.role_assignment_conditions.tenant_rbac, "f58310d9-a9f6-439a-9e8d-f62e7b41a168")
      && !strcontains(module.deploy.role_assignment_conditions.tenant_rbac, "8e3af657-a8ff-443c-a75c-2fe8c4bcb635")
    && strcontains(module.deploy.role_assignment_conditions.tenant_rbac, "{'ServicePrincipal', 'Group'}"))
    error_message = "The RBAC admin role must carry the allow-list condition, for service principals and groups only."
  }
  assert {
    condition     = azurerm_role_assignment.platform_admin_owner.role_definition_name == "Owner" && azurerm_role_assignment.platform_admin_owner.principal_type == "Group"
    error_message = "The platform admin group's Owner grant lives here, applied by a person."
  }
  assert {
    condition     = output.deploy_identity.subjects == ["repo:euginevd/landing-zones:environment:azure-prod"]
    error_message = "Deploy must trust only the azure-prod environment."
  }
}
