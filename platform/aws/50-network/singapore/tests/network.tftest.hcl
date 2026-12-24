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
    outputs = { organization_id = "o-reef000001", root_id = "r-abcd" }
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
        infrastructure    = "arn:aws:organizations::111111111111:ou/o-reef000001/ou-abcd-infr0001"
        workloads_prod    = "arn:aws:organizations::111111111111:ou/o-reef000001/ou-abcd-prod0001"
        workloads_nonprod = "arn:aws:organizations::111111111111:ou/o-reef000001/ou-abcd-nonp0001"
        sandbox           = "arn:aws:organizations::111111111111:ou/o-reef000001/ou-abcd-sand0001"
      }
    }
  }
}

override_data {
  target = data.terraform_remote_state.sydney[0]
  values = {
    outputs = {
      core = {
        ipam_id           = "ipam-0mock0000000000001"
        env_pool_ids      = {}
        global_network_id = "global-network-0mock000000000001"
        core_network_id   = "core-network-0mock0000000000001"
        core_network_arn  = "arn:aws:networkmanager::200000000011:core-network/core-network-0mock0000000000001"
        dx_gateway_id     = "11111111-2222-3333-4444-555555555555"
      }
    }
  }
}

run "singapore_hub" {
  command = plan

  assert {
    condition     = length(module.core) == 0 && length(aws_fms_admin_account.this) == 0
    error_message = "Global pieces are created once, from Sydney."
  }
  assert {
    condition     = local.firewall_log_days == 1
    error_message = "Singapore keeps its firewall logs for the shortest time it can: the copy is in Sydney (decision 0084)."
  }
  assert {
    condition     = module.hub.vpc_cidrs.inspection == "10.84.0.0/20"
    error_message = "The hub must sit in this region's shared range."
  }
  assert {
    condition     = toset(module.hub.vpn_peers) == toset(["azure", "gcp"])
    error_message = "Hybrid links for this region are wrong."
  }
  assert {
    condition     = length(module.edge.policy_ids) == 5
    error_message = "Regional Firewall Manager policies only; CloudFront is covered from Sydney."
  }
}
