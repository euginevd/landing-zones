mock_provider "google" {
  source = "../../../../tests/modules/mocks/google"
}
mock_provider "google-beta" {}
mock_provider "azuread" {
  source = "../../../../tests/modules/mocks/azuread"
}

override_module {
  target  = module.project.module.project
  outputs = { project_id = "bank-amla-prod", project_number = "300000000001" }
}

override_data {
  target = data.terraform_remote_state.bootstrap
  values = { outputs = { pool_name = "projects/100000000101/locations/global/workloadIdentityPools/github" } }
}

override_data {
  target = data.terraform_remote_state.org
  values = { outputs = { folders = { production = "folders/200000000003", nonproduction = "folders/200000000004", development = "folders/200000000005", sandbox = "folders/200000000006", decommissioned = "folders/200000000009" } } }
}

override_data {
  target = data.terraform_remote_state.network[0]
  values = { outputs = { core = {
    networks        = { prod = { id = "projects/bank-infra-vpc-prod/global/networks/vpc-prod" } }
    internal_ranges = { "sydney/prod" = { id = "projects/bank-infra-vpc-prod/locations/global/internalRanges/ir-prod-sydney", cidr = "10.128.0.0/15" } }
  } } }
}

override_data {
  target = data.terraform_remote_state.security[0]
  values = { outputs = { perimeter = { name = "accessPolicies/500000000001/servicePerimeters/lz_customer_data" } } }
}

variables {
  app            = "amla"
  environment    = "prod"
  region         = "sydney"
  company        = "bank"
  cost_centre    = "cc-4521"
  data_class     = "restricted"
  criticality    = "critical"
  ticket         = "RITM0012345"
  monthly_budget = 10000
  budget_emails  = ["amla@bank.example.com"]
  contacts       = { security = "amla@bank.example.com", billing = "amla@bank.example.com", operations = "amla@bank.example.com", phone = "+61 2 5550 1234" }
}

# Step 9 done when (part): one request file produces a project the team can deploy to.
run "vend" {
  command = apply
  assert {
    condition     = output.project_id == "bank-amla-prod" && output.folder == "folders/200000000003" && output.subnet.attached
    error_message = "One request gives a project in Production on the prod Shared VPC."
  }
  assert {
    condition     = output.perimeter == "accessPolicies/500000000001/servicePerimeters/lz_customer_data"
    error_message = "Restricted data puts the project inside the customer data perimeter."
  }
  assert {
    condition     = one(output.deploy_identity.subjects) == "repo:bank/amla:environment:prod"
    error_message = "The deploy SA trusts only the team's repo."
  }
  assert {
    condition     = output.readonly_group.display_name == "cld-amla-prod-readonly"
    error_message = "The team's read-only group follows the naming standard."
  }
}

# Step 13 done when (part): an unapproved service is refused.
run "unapproved_service_refused" {
  command = plan
  variables {
    extra_apis = ["notebooks.googleapis.com"]
  }
  expect_failures = [var.extra_apis]
}
