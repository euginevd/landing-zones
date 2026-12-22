mock_provider "google" {
  source = "../../../../tests/modules/mocks/google"
}
mock_provider "google-beta" {
  source = "../../../../tests/modules/mocks/google"
}

override_data {
  target = data.terraform_remote_state.org
  values = { outputs = { folders = { sandbox = "folders/200000000006" } } }
}

override_data {
  target = data.terraform_remote_state.sydney[0]
  values = { outputs = { core = {
    hub_id = "projects/reef-infra-network/locations/global/hubs/ncc-lz"
    networks = { for k, p in { hub = "reef-infra-network", prod = "reef-infra-vpc-prod", nonprod = "reef-infra-vpc-nonprod", dev = "reef-infra-vpc-dev" } : k => {
      id = "projects/${p}/global/networks/vpc-${k}", self_link = "https://www.googleapis.com/compute/v1/projects/${p}/global/networks/vpc-${k}", project = p
    } }
  } } }
}

override_data {
  target = module.region.data.google_secret_manager_secret_version.psk
  values = { secret_data = "mock-not-a-secret" }
}

run "melbourne" {
  command = apply
  assert {
    condition     = length(output.region.inspection.associations) == 12 && output.edge == null
    error_message = "Every VPC is inspected in every zone; the load balancer stays in Sydney."
  }
}

run "melbourne_dns" {
  command = apply
  assert {
    condition     = output.region.dns_inbound == "10.140.0.2"
    error_message = "Melbourne's inbound DNS IP matches what AWS and Azure forward to."
  }
}
