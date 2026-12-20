mock_provider "azapi" {
  source = "../../../tests/modules/mocks/azapi"
}

override_module {
  target = module.sub
  outputs = {
    subscription_id              = "00000000-0000-0000-0000-000000000201"
    umi_client_ids               = { deploy = "00000000-0000-0000-0000-0000000002c1" }
    umi_principal_ids            = { deploy = "00000000-0000-0000-0000-0000000002p1" }
    virtual_network_resource_ids = { main = "/subscriptions/00000000-0000-0000-0000-000000000201/resourceGroups/rg-frda-prod-network/providers/Microsoft.Network/virtualNetworks/vnet-frda-prod" }
  }
}

variables {
  name              = "frda-prod"
  billing_scope     = "/providers/Microsoft.Billing/billingAccounts/0000000/enrollmentAccounts/000000"
  workload          = "Production"
  management_groups = { corp = "bank-corp", online = "bank-online", decommissioned = "bank-decommissioned" }
  location          = "australiaeast"
  network = {
    ipam_pool_id  = "/subscriptions/00000000-0000-0000-0000-000000000102/resourceGroups/rg-lz-connectivity-syd/providers/Microsoft.Network/networkManagers/avnm-lz/ipamPools/pool-sydney-prod"
    prefix_length = 24
    hub_id        = "/subscriptions/00000000-0000-0000-0000-000000000102/resourceGroups/rg-lz-hub-syd/providers/Microsoft.Network/virtualHubs/vhub-lz-syd"
    dns_servers   = ["10.100.2.4"]
  }
  team_group_object_id = "00000000-0000-0000-0000-000000000031"
  github               = { owner = "bank", repository = "frda", environments = ["prod"] }
  budget               = { amount = 5000, contacts = ["frda@bank.example.com"] }
  contacts             = { security = "frda-security@bank.example.com", billing = "cc-7001-owner@bank.example.com", operations = "frda@bank.example.com", phone = "+61 2 5550 1234" }
  tags                 = { app = "frda", owner = "frda", "backup-tier" = "tier-critical" }
}

run "active" {
  command = apply
  assert {
    condition     = output.management_group == "bank-corp" && output.lifecycle.hub_connected
    error_message = "A new private app lands in Corp, connected to the hub."
  }
  assert {
    condition     = one(output.deploy_identity.subjects) == "repo:bank/frda:environment:prod"
    error_message = "The deploy identity trusts only the team repo's environment."
  }
  assert {
    condition     = contains(output.lifecycle.team_access, "team_reader") && contains(output.deploy_identity.roles, "rbac_admin")
    error_message = "People get Reader; the pipeline deploys."
  }
  assert {
    condition     = strcontains(output.rbac_condition, "4633458b-17de-408a-b874-0445c86b69e6") && strcontains(output.rbac_condition, "'ServicePrincipal'")
    error_message = "The deploy identity can only grant listed roles to service principals."
  }
}

run "contacts" {
  command = plan
  assert {
    condition     = azapi_resource.security_contact.body.properties.emails == "frda-security@bank.example.com;frda@bank.example.com;soc@bank.example.com"
    error_message = "Defender mails the team's security and operations mailboxes and keeps the SOC."
  }
  assert {
    condition     = azapi_resource.security_contact.parent_id == "/subscriptions/00000000-0000-0000-0000-000000000201"
    error_message = "The contact is set on the vended subscription."
  }
  assert {
    condition     = azapi_resource.cspm.body.properties.pricingTier == "Standard" && length(azapi_resource.cspm.body.properties.extensions) == 5
    error_message = "Defender CSPM is on for every vended subscription."
  }
}

run "bad_contact" {
  command = plan
  variables {
    contacts = { security = "frda", billing = "b@bank.example.com", operations = "o@bank.example.com", phone = "+61 2 5550 1234" }
  }
  expect_failures = [var.contacts]
}

run "online" {
  command = plan
  variables { internet_facing = true }
  assert {
    condition     = output.management_group == "bank-online"
    error_message = "Approved internet-facing apps go to Online."
  }
}

run "decommission_hold" {
  command = plan
  variables { decommission = "2099-01-01" }
  assert {
    condition = (output.management_group == "bank-decommissioned" && !output.lifecycle.hub_connected
    && length(output.lifecycle.team_access) == 0 && length(output.deploy_identity.roles) == 0 && !output.lifecycle.cancelled)
    error_message = "Decommissioning moves the subscription, disconnects it, strips access, and holds before cancelling."
  }
}

run "decommission_cancel" {
  command = plan
  variables { decommission = "2026-01-01" }
  assert {
    condition     = output.lifecycle.cancelled && length(azapi_resource_action.cancel) == 1
    error_message = "After the 30-day hold, the pipeline cancels the subscription."
  }
  assert {
    condition     = !output.lifecycle.vnet_kept
    error_message = "The VNet is deleted at cancellation, returning its block to the IPAM pool."
  }
}
