mock_provider "google" {
  source = "../../../tests/modules/mocks/google"
}

# Step 7 done when: a new public app is reachable only through the central load balancer, and one without Cloud Armor is flagged.
run "edge" {
  command = apply
  variables {
    org_id     = "100000000001"
    project_id = "bank-infra-network"
    apps = {
      "payments-portal" = { hostnames = ["pay.bank.example.com"], region = "australia-southeast1", service_attachment = "projects/bank-payments-portal-prod/regions/australia-southeast1/serviceAttachments/portal" }
    }
    labels      = { app = "landing-zone" }
    hub_network = "projects/bank-infra-network/global/networks/vpc-hub"
    hub_subnets = { "australia-southeast1" = "projects/bank-infra-network/regions/australia-southeast1/subnetworks/snet-hub-syd" }
  }
  assert {
    condition     = output.apps["payments-portal"].scheme == "EXTERNAL_MANAGED" && output.apps["payments-portal"].security_policy == google_compute_security_policy.edge.id
    error_message = "The app is behind the central load balancer with Cloud Armor."
  }
  assert {
    condition     = google_compute_region_network_endpoint_group.app["payments-portal"].network_endpoint_type == "PRIVATE_SERVICE_CONNECT"
    error_message = "The load balancer reaches the team's service privately."
  }
  assert {
    condition     = output.waf.adaptive && contains(output.waf.rules, "sqli-v33-stable")
    error_message = "OWASP rules and Adaptive Protection are on."
  }
  assert {
    condition     = strcontains(output.unprotected_check, "!has(resource.securityPolicy)")
    error_message = "A backend without Cloud Armor is flagged."
  }
}
