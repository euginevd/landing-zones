mock_provider "google" {
  source = "../../../tests/modules/mocks/google"
}

run "config" {
  module {
    source = "../platform-config"
  }
}

run "core" {
  command = apply
  variables {
    org_id         = "100000000001"
    projects       = { network = "reef-infra-network", prod = "reef-infra-vpc-prod", nonprod = "reef-infra-vpc-nonprod", dev = "reef-infra-vpc-dev" }
    regions        = { for r, v in run.config.regions : r => { location = v.location, ranges = run.config.networks[r] } }
    sandbox_folder = "folders/200000000006"
    dns_forwarders = { "corp.reef.example.com" = ["10.0.0.10"], "azure.reef.internal" = ["10.100.2.4", "10.108.2.4"] }
    labels         = { app = "plat" }
  }
  assert {
    condition     = length(output.spokes) == 4 && google_network_connectivity_hub.this.preset_topology == "MESH"
    error_message = "Every VPC is a spoke on the one hub."
  }
  assert {
    condition     = output.org_rules.prod_from_lower.action == "deny" && contains(output.org_rules.prod_from_lower.dst, "10.128.0.0/15")
    error_message = "Lower environments can't reach prod in any region."
  }
  assert {
    condition     = output.org_rules.inspect_internet.action == "apply_security_profile_group" && output.security_profile_group.type == "ngfw"
    error_message = "Egress is inspected by Cloud NGFW Enterprise."
  }
  # Teams share one VPC per environment, so the egress rule is what puts one company's traffic to another through inspection.
  assert {
    condition     = output.org_rules.inspect_internet.dst[0] == "0.0.0.0/0" && length([for r in values(output.org_rules) : r if r.direction == "EGRESS" && r.priority < output.org_rules.inspect_internet.priority]) == 0
    error_message = "Private traffic between teams must meet the inspection rule before any other egress rule."
  }
  assert {
    condition     = output.internal_ranges["sydney/prod"].cidr == "10.128.0.0/15" && output.internal_ranges["singapore/dev"].cidr == "10.147.0.0/16"
    error_message = "Each VPC reserves its ranges from the IP plan."
  }
  assert {
    condition     = output.dns.internal == "gcp.reef.internal." && output.dns.forwarded["azure.reef.internal"][0] == "10.100.2.4"
    error_message = "DNS forwards to the other clouds' resolvers."
  }
}

run "palo_alto" {
  command = plan
  variables {
    org_id         = "100000000001"
    projects       = { network = "reef-infra-network", prod = "reef-infra-vpc-prod", nonprod = "reef-infra-vpc-nonprod", dev = "reef-infra-vpc-dev" }
    regions        = { for r, v in run.config.regions : r => { location = v.location, ranges = run.config.networks[r] } }
    sandbox_folder = "folders/200000000006"
    dns_forwarders = {}
    labels         = {}
    firewall       = { type = "paloalto", intercept_endpoint_group = "projects/reef-infra-network/locations/global/interceptEndpointGroups/panos" }
  }
  assert {
    condition     = google_network_security_security_profile.this.type == "CUSTOM_INTERCEPT"
    error_message = "Palo Alto VM-Series can take over inspection."
  }
}
