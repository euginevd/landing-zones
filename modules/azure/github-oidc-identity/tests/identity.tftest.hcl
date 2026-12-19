mock_provider "azurerm" {
  source = "../../../tests/modules/mocks/azurerm"
}

variables {
  name                = "id-lz-deploy"
  resource_group_name = "rg-lz-identity-syd"
  location            = "australiaeast"
  github_repository   = "euginevd/landing-zones"
  subjects            = ["environment:azure-prod", "ref:refs/heads/main"]
  role_assignments    = { root = { scope = "/providers/Microsoft.Management/managementGroups/bank", role = "Owner" } }
}

run "trusts_only_this_repo" {
  command = apply
  assert {
    condition     = alltrue([for s in output.subjects : startswith(s, "repo:euginevd/landing-zones:")]) && length(output.subjects) == 2
    error_message = "Every credential must trust this repo only."
  }
  assert {
    condition     = output.roles.root == "Owner"
    error_message = "Role assignment missing."
  }
}

run "no_wildcards" {
  command = plan
  variables { subjects = ["environment:*"] }
  expect_failures = [var.subjects]
}
