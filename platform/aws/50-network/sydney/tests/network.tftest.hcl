mock_provider "aws" {
  source = "../../../../tests/modules/mocks/aws"
}
mock_provider "aws" {
  alias  = "network"
  source = "../../../../tests/modules/mocks/aws"
}
mock_provider "aws" {
  alias  = "security"
  source = "../../../../tests/modules/mocks/aws"
}

override_data {
  target = data.terraform_remote_state.bootstrap
  values = {
    outputs = { organization_id = "o-arcvault01", root_id = "r-abcd" }
  }
}

override_data {
  target = data.terraform_remote_state.org
  values = {
    outputs = {
      account_ids = {
        "sec-security-tooling" = "200000000002"
        "infra-network"        = "200000000011"
      }
      ou_arns = {
        infrastructure    = "arn:aws:organizations::111111111111:ou/o-arcvault01/ou-abcd-infr0001"
        workloads_prod    = "arn:aws:organizations::111111111111:ou/o-arcvault01/ou-abcd-prod0001"
        workloads_nonprod = "arn:aws:organizations::111111111111:ou/o-arcvault01/ou-abcd-nonp0001"
        sandbox           = "arn:aws:organizations::111111111111:ou/o-arcvault01/ou-abcd-sand0001"
      }
    }
  }
}

# Done when: the core network spans all three regions, segments stay isolated, and no ranges overlap.
run "core_network" {
  command = plan

  assert {
    condition     = length(module.ip_plan.overlaps) == 0
    error_message = "No IP ranges may overlap, across clouds and on-premises."
  }
  assert {
    condition     = length(module.core[0].core_network_policy["core-network-configuration"]["edge-locations"]) == 3
    error_message = "The core network must span Sydney, Melbourne and Singapore."
  }
  assert {
    condition     = length([for a in module.core[0].core_network_policy["segment-actions"] : a if a.action == "share"]) == 0
    error_message = "Segments must stay isolated."
  }
  assert {
    condition     = module.hub.vpc_cidrs.inspection == "10.68.0.0/20"
    error_message = "Sydney's hub must sit in Sydney's shared range."
  }
  assert {
    condition     = aws_fms_admin_account.this[0].account_id == "200000000002" && aws_vpc_ipam_organization_admin_account.this[0].delegated_admin_account_id == "200000000011"
    error_message = "Firewall Manager goes to sec-security-tooling, IPAM to infra-network."
  }
}

run "edge_policies" {
  command = plan

  assert {
    condition     = length(module.edge.policy_ids) == 7
    error_message = "Sydney carries the regional and the CloudFront Firewall Manager policies."
  }
}
