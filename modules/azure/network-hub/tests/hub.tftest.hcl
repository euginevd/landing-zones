mock_provider "azurerm" {
  source = "../../../tests/modules/mocks/azurerm"
}

variables {
  region         = "sydney"
  code           = "syd"
  location       = "australiaeast"
  virtual_wan_id = "/subscriptions/00000000-0000-0000-0000-000000000102/resourceGroups/rg-lz-connectivity-syd/providers/Microsoft.Network/virtualWans/vwan-lz"
  hub_prefix     = "10.100.0.0/23"
  dns_prefix     = "10.100.2.0/24"
  region_block   = "10.96.0.0/13"
  environments   = { prod = "10.96.0.0/15", nonprod = "10.98.0.0/15", shared = "10.100.0.0/15", sandbox = "10.102.0.0/15" }
  onprem_ranges  = ["10.0.0.0/12", "10.16.0.0/12", "172.16.0.0/12"]
  expressroute = {
    peering_location = "Equinix-Sydney-SY3"
    bandwidth_gbps   = 10
    circuit_gbps     = 5
    vlan_id          = 100
    peer_asn         = 65010
    primary_subnet   = "169.254.10.0/30"
    secondary_subnet = "169.254.10.4/30"
  }
  expressroute_port = {
    macsec_cak_secret = "https://kv-lz-conn-syd.vault.azure.net/secrets/macsec-cak"
    macsec_ckn_secret = "https://kv-lz-conn-syd.vault.azure.net/secrets/macsec-ckn"
    identity_id       = "/subscriptions/00000000-0000-0000-0000-000000000102/resourceGroups/rg-lz-hub-syd/providers/Microsoft.ManagedIdentity/userAssignedIdentities/id-erport-syd"
  }
  vpn_sites                       = { onprem = { ip = "203.0.113.20", asn = 65010, bgp_peer = "169.254.21.1", psk_secret_id = "x" } }
  vpn_psks                        = { onprem = "mock-not-a-secret" }
  dns_forwarders                  = { "corp.reef.example.com" = ["10.0.0.10"], "aws.reef.internal" = ["10.68.2.4"] }
  network_manager_id              = "/subscriptions/00000000-0000-0000-0000-000000000102/resourceGroups/rg-lz-connectivity-syd/providers/Microsoft.Network/networkManagers/avnm-lz"
  security_admin_configuration_id = "/subscriptions/00000000-0000-0000-0000-000000000102/resourceGroups/rg-lz-connectivity-syd/providers/Microsoft.Network/networkManagers/avnm-lz/securityAdminConfigurations/sac-lz-baseline"
  log_analytics_workspace_id      = "/subscriptions/00000000-0000-0000-0000-000000000101/resourceGroups/rg-lz-management-syd/providers/Microsoft.OperationalInsights/workspaces/law-lz-ops-syd"
}

run "azure_firewall" {
  command = apply

  assert {
    condition     = output.firewall.type == "azure" && output.firewall.sku == "Premium" && output.idps_mode == "Deny"
    error_message = "Default hub firewall is Azure Firewall Premium with IDPS in deny."
  }
  assert {
    condition     = output.routing_intent.PrivateTraffic.next_hop == output.firewall.id && output.routing_intent.InternetTraffic.next_hop == output.firewall.id
    error_message = "Routing intent must send private and internet traffic through the firewall."
  }
  assert {
    condition     = output.firewall_rules["deny-prod-nonprod"] == "Deny"
    error_message = "Prod and nonprod never talk directly."
  }
  assert {
    condition     = alltrue([for c in output.expressroute.macsec_cipher : c == "GcmAesXpn256"])
    error_message = "ExpressRoute Direct links must use MACsec."
  }
  assert {
    condition     = output.vpn_sites.onprem.protocol == "IKEv2" && output.vpn_sites.onprem.encryption == "GCMAES256"
    error_message = "VPN backup must be IKEv2 with AES-GCM."
  }
  assert {
    condition     = output.dns_resolver_ip == "10.100.2.4"
    error_message = "Inbound resolver gets a fixed IP for forwarders."
  }
}

run "palo_alto" {
  command = apply
  variables {
    firewall     = { type = "paloalto", panorama_config_secret_id = "/subscriptions/00000000-0000-0000-0000-000000000102/resourceGroups/rg-lz-hub-syd/providers/Microsoft.KeyVault/vaults/kv-lz-conn-syd/secrets/panorama" }
    expressroute = null
    vpn_sites    = {}
  }
  assert {
    condition     = output.firewall.type == "paloalto" && output.routing_intent.PrivateTraffic.next_hop == output.firewall.id
    error_message = "With Palo Alto, routing intent points at the Cloud NGFW appliance."
  }
}

run "palo_alto_needs_panorama" {
  command = plan
  variables { firewall = { type = "paloalto" } }
  expect_failures = [var.firewall]
}
