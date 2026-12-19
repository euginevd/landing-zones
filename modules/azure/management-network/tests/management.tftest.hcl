mock_provider "azurerm" {
  source = "../../../tests/modules/mocks/azurerm"
}

variables {
  code        = "syd"
  location    = "australiaeast"
  vnet_prefix = "10.100.8.0/22"
  dns_servers = ["10.100.2.4"]
  private_dns_zone_ids = {
    "privatelink.blob.core.windows.net" = "/subscriptions/00000000-0000-0000-0000-000000000102/resourceGroups/rg-lz-dns-syd/providers/Microsoft.Network/privateDnsZones/privatelink.blob.core.windows.net"
    "privatelink.vaultcore.azure.net"   = "/subscriptions/00000000-0000-0000-0000-000000000102/resourceGroups/rg-lz-dns-syd/providers/Microsoft.Network/privateDnsZones/privatelink.vaultcore.azure.net"
  }
  targets = {
    st-state = { id = "/subscriptions/00000000-0000-0000-0000-000000000101/resourceGroups/rg-lz-tfstate-syd/providers/Microsoft.Storage/storageAccounts/banklztfstatesyd", subresource = "blob" }
    kv-state = { id = "/subscriptions/00000000-0000-0000-0000-000000000101/resourceGroups/rg-lz-tfstate-syd/providers/Microsoft.KeyVault/vaults/kv-lz-tfstate-syd", subresource = "vault" }
  }
  tags = {}
}

run "private_endpoints" {
  command = apply
  assert {
    condition     = endswith(output.endpoints["st-state"].zone, "privatelink.blob.core.windows.net") && endswith(output.endpoints["kv-state"].zone, "privatelink.vaultcore.azure.net")
    error_message = "Each endpoint registers in the zone for its service."
  }
  assert {
    condition     = join(",", keys(output.inbound["runners"])) == "deny-in" && output.inbound["pe"]["allow-https-in"] == "Allow"
    error_message = "Nothing connects in to runners; endpoints take HTTPS only."
  }
}

run "unknown_subresource" {
  command = plan
  variables {
    targets = { bad = { id = "/subscriptions/00000000-0000-0000-0000-000000000101/resourceGroups/rg-mock/providers/Microsoft.Sql/servers/mock", subresource = "sqlServer" } }
  }
  expect_failures = [var.targets]
}
