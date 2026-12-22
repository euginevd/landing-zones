mock_provider "azuread" {
  source = "../../../tests/modules/mocks/azuread"
}
mock_provider "azurerm" {
  source = "../../../tests/modules/mocks/azurerm"
}

variables {
  connectors = {
    wiz          = { app_id = "00000000-0000-0000-0000-00000000f101", roles = ["Reader", "Key Vault Reader"] }
    cloudability = { app_id = "00000000-0000-0000-0000-00000000f107", roles = ["Cost Management Reader"] }
  }
  scope = "/providers/Microsoft.Management/managementGroups/reef"
}

run "connectors" {
  command = apply
  assert {
    condition     = length(azurerm_role_assignment.tool) == 3 && azurerm_role_assignment.tool["wiz/Reader"].scope == var.scope
    error_message = "Each tool gets only its listed roles, at the group's root."
  }
}

run "owner_refused" {
  command = plan
  variables {
    connectors = { rogue = { app_id = "00000000-0000-0000-0000-00000000f199", roles = ["Owner"] } }
  }
  expect_failures = [var.connectors]
}
