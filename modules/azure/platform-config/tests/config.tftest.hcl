run "live" {
  command = plan
  assert {
    condition     = output.management_groups.corp == "bank-corp" && output.regions.melbourne.pair == "australiaeast"
    error_message = "Live hierarchy or region pair is wrong."
  }
  assert {
    condition     = output.shared_networks.sydney.hub == "10.100.0.0/23" && output.shared_networks.sydney.identity == "10.100.3.0/24"
    error_message = "Sydney platform ranges must come from Azure's shared /15."
  }
}

run "canary" {
  command = plan
  variables { canary = true }
  assert {
    condition     = alltrue([for k, v in output.management_groups : startswith(v, "bank-canary")])
    error_message = "Every canary management group must sit under bank-canary."
  }
}
