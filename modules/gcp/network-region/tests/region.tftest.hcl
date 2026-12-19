mock_provider "google" {
  source = "../../../tests/modules/mocks/google"
}

run "config" {
  module {
    source = "../platform-config"
  }
}

variables {
  region   = "sydney"
  location = "australia-southeast1"
  code     = "syd"
  org_id   = "100000000001"
  networks = { for k, p in { hub = "bank-infra-network", prod = "bank-infra-vpc-prod", nonprod = "bank-infra-vpc-nonprod", dev = "bank-infra-vpc-dev" } : k => {
    id = "projects/${p}/global/networks/vpc-${k}", self_link = "https://www.googleapis.com/compute/v1/projects/${p}/global/networks/vpc-${k}", project = p
  } }
  hub_id = "projects/bank-infra-network/locations/global/hubs/ncc-lz"
  labels = { app = "landing-zone" }
}

run "sydney" {
  command = apply
  variables {
    ranges       = run.config.networks.sydney
    interconnect = { location = "https://www.googleapis.com/compute/v1/projects/bank-infra-network/global/interconnectLocations/syd-zone1-1605", vlan_ids = [301, 302] }
    vpn_sites    = { onprem = { peer_ips = ["203.0.113.21"], asn = 65010 } }
  }
  override_data {
    target = data.google_secret_manager_secret_version.psk["onprem"]
    values = { secret_data = "mock-not-a-secret" }
  }
  assert {
    condition     = output.dns_inbound_ip == "10.132.0.2"
    error_message = "Sydney's inbound DNS IP matches what AWS and Azure forward to."
  }
  assert {
    condition     = length(output.inspection.associations) == 12 && output.inspection.type == "ngfw"
    error_message = "Every VPC is inspected in every zone."
  }
  assert {
    condition     = alltrue([for i in values(output.interconnect) : i.macsec]) && length(output.interconnect) == 2
    error_message = "Two Dedicated Interconnects with MACsec."
  }
  assert {
    condition     = alltrue([for t in values(output.vpn_tunnels) : t.ike == 2 && one(t.cipher) == "AES-GCM-256"])
    error_message = "HA VPN backup uses IKEv2 with AES-GCM-256."
  }
}
