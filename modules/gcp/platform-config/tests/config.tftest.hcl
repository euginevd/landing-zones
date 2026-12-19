run "config" {
  command = plan
  assert {
    condition     = output.networks.sydney.prod == "10.128.0.0/15" && output.networks.melbourne.hub == "10.140.0.0/24"
    error_message = "GCP ranges come from GCP's /11 in the IP plan."
  }
  assert {
    condition     = output.dns_inbound.sydney == "10.132.0.2" && output.dns_inbound.melbourne == "10.140.0.2"
    error_message = "Inbound DNS IPs must match what AWS and Azure forward gcp.bank.internal to."
  }
  assert {
    condition     = output.environments.test.folder == "nonproduction" && output.environments.sbx.host == null
    error_message = "Test lives in Nonproduction; Sandbox has no Shared VPC."
  }
}
