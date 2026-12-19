mock_provider "azurerm" {
  source = "../../../../tests/modules/mocks/azurerm"
}

override_data {
  target = data.terraform_remote_state.logging
  values = { outputs = { ops_workspace_id = "/subscriptions/00000000-0000-0000-0000-000000000101/resourceGroups/rg-lz-management-syd/providers/Microsoft.OperationalInsights/workspaces/law-lz-ops-syd" } }
}

override_data {
  target = data.terraform_remote_state.sydney[0]
  values = {
    outputs = {
      core = {
        virtual_wan_id = "/subscriptions/00000000-0000-0000-0000-000000000102/resourceGroups/rg-lz-connectivity-syd/providers/Microsoft.Network/virtualWans/vwan-lz"
        ddos_plan_id   = "/subscriptions/00000000-0000-0000-0000-000000000102/resourceGroups/rg-lz-connectivity-syd/providers/Microsoft.Network/ddosProtectionPlans/ddos-lz-syd"
        private_dns_zone_ids = {
          "privatelink.blob.core.windows.net" = "/subscriptions/00000000-0000-0000-0000-000000000102/resourceGroups/rg-lz-dns-syd/providers/Microsoft.Network/privateDnsZones/privatelink.blob.core.windows.net"
          "privatelink.vaultcore.azure.net"   = "/subscriptions/00000000-0000-0000-0000-000000000102/resourceGroups/rg-lz-dns-syd/providers/Microsoft.Network/privateDnsZones/privatelink.vaultcore.azure.net"
        }
        network_manager_id              = "/subscriptions/00000000-0000-0000-0000-000000000102/resourceGroups/rg-lz-connectivity-syd/providers/Microsoft.Network/networkManagers/avnm-lz"
        security_admin_configuration_id = "/subscriptions/00000000-0000-0000-0000-000000000102/resourceGroups/rg-lz-connectivity-syd/providers/Microsoft.Network/networkManagers/avnm-lz/securityAdminConfigurations/sac-lz-baseline"
        ipam_pools                      = {}
        ipam_ranges                     = {}
        admin_rules                     = {}
      }
    }
  }
}

run "singapore" {
  command = apply

  assert {
    condition     = output.hub.routing_intent.PrivateTraffic.next_hop == output.hub.firewall.id && output.hub.routing_intent.InternetTraffic.next_hop == output.hub.firewall.id
    error_message = "Private and internet traffic must go through the hub firewall."
  }
  assert {
    condition     = output.hub.dns_resolver == "10.116.2.4"
    error_message = "Resolver IP must come from this region's shared range."
  }
  assert {
    condition     = output.edge == null
    error_message = "Global pieces are only created from Sydney."
  }
  assert {
    condition     = output.hub.expressroute == null && toset(keys(output.hub.vpn_sites)) == toset(["aws", "gcp"])
    error_message = "Singapore has no on-premises link and IPsec to AWS and GCP."
  }
  assert {
    condition     = join(",", output.management.endpoints) == "kv-links"
    error_message = "This region's link secrets vault is reached over a private endpoint."
  }
}
