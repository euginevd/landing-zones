mock_provider "alz" {}
mock_provider "azapi" {
  source = "../../../tests/modules/mocks/azapi"
}
mock_provider "time" {}
mock_provider "random" {}

# The alz provider needs Azure to resolve built-in policies, and Terraform can't mock its nested
# data attributes, so the module is replaced by what it creates from the library files.
override_module {
  target = module.alz
  outputs = {
    management_group_resource_ids = { for m in jsondecode(file("../lib/bank-hierarchy.alz_architecture_definition.json")).management_groups :
    m.id => "/providers/Microsoft.Management/managementGroups/${m.id}" if !m.exists }
  }
}

override_module {
  target = module.canary
  outputs = {
    management_group_resource_ids = { for m in jsondecode(file("../lib/bank-canary-hierarchy.alz_architecture_definition.json")).management_groups :
    m.id => "/providers/Microsoft.Management/managementGroups/${m.id}" if !m.exists }
  }
}

run "hierarchy" {
  command = apply

  assert {
    condition = alltrue([for k in ["bank", "bank-platform", "bank-management", "bank-connectivity", "bank-identity", "bank-security",
    "bank-landingzones", "bank-corp", "bank-online", "bank-sandbox", "bank-decommissioned", "bank-transitional"] : contains(keys(output.management_group_ids), k)])
    error_message = "Every management group in docs/spec/azure.md section 2 must be created."
  }
  assert {
    condition     = output.hierarchy["bank-security"] == "bank-platform" && output.hierarchy["bank-corp"] == "bank-landingzones" && output.hierarchy["bank-transitional"] == "bank"
    error_message = "Security sits under Platform, Corp under Landing zones, Transitional under the bank root."
  }
  assert {
    condition     = length([for k in keys(output.hierarchy) : k if can(regex("prod", k))]) == 0
    error_message = "No environment management groups (Microsoft's guidance)."
  }

  # The canary copy matches the live hierarchy, prefix aside.
  assert {
    condition     = { for k, v in output.hierarchy : replace(k, "bank", "bank-canary") => (v == null ? null : replace(v, "bank", "bank-canary")) } == output.canary_hierarchy
    error_message = "Canary hierarchy must mirror the live one."
  }
  assert {
    condition     = length(output.canary_management_group_ids) == length(output.management_group_ids)
    error_message = "Canary must create the same number of management groups."
  }

  # Only the pipeline can create management groups.
  assert {
    condition     = output.hierarchy_settings.require_authorization && output.hierarchy_settings.default_management_group == "bank-decommissioned"
    error_message = "Hierarchy settings must require authorisation, and new subscriptions must land in Decommissioned."
  }
  assert {
    condition     = output.subscription_placement.security.management_group_name == "bank-security" && output.subscription_placement.forensics.management_group_name == "bank-security"
    error_message = "Security subscriptions belong in the Security management group."
  }
}
