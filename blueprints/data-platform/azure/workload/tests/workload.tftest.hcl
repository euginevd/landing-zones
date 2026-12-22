mock_provider "azurerm" {
  source = "../../../../tests/modules/mocks/azurerm"
}
mock_provider "github" {}
mock_provider "azapi" {
  source = "../../../../tests/modules/mocks/azapi"
}

override_data {
  target = module.base.data.azurerm_virtual_network.team[0]
  values = { name = "vnet-doca-prod", address_space = ["10.96.8.0/22"] }
}

override_data {
  target = module.base.data.terraform_remote_state.network[0]
  values = { outputs = { core = { private_dns_zone_ids = { for z in ["privatelink.dfs.core.windows.net", "privatelink.blob.core.windows.net", "privatelink.vaultcore.azure.net"] :
  z => "/subscriptions/00000000-0000-0000-0000-000000000102/resourceGroups/rg-lz-dns-syd/providers/Microsoft.Network/privateDnsZones/${z}" } } } }
}

variables {
  app              = "doca"
  environment      = "prod"
  region           = "sydney"
  subscription_id  = "00000000-0000-0000-0000-000000000201"
  deploy_client_id = "00000000-0000-0000-0000-0000000002c1"
  tags             = { app-code = "doca", owner = "doca-owners", "backup-tier" = "tier-important" }
  owns_repo        = true
  team_slug        = "doca"
  environments     = ["dev", "prod"]
  template_values = {
    repo  = "doca", app = "doca", ticket = "RITM0012402"
    cloud = "azure", environments = "dev, prod", cost_centre = "cc-4620", data_class = "confidential"
  }
}

# Issue 215 done when (part): a data-platform request vends a private lake with a group-owned key.
run "private_lake" {
  command = apply
  assert {
    condition     = output.lake.hns && output.lake.public_access == "Disabled" && !output.lake.shared_keys && output.lake.cmk
    error_message = "The lake is ADLS Gen2, private, keyless for people and encrypted with the group's key (GR-04)."
  }
  assert {
    condition     = join(",", output.lake.zones) == "curated,raw" && toset(output.lake.endpoints) == toset(["dfs", "blob", "vault"])
    error_message = "Each zone is a container, reached only through private endpoints."
  }
  assert {
    condition     = output.repo.variables.LAKE_STORAGE_ACCOUNT == "stdocaprodsyddl" && output.state_backend.use_oidc
    error_message = "The team repo gets the lake's name and deploys with OIDC."
  }
  assert {
    condition     = output.lake.replication == "ZRS"
    error_message = "Important workloads keep the lake zone-redundant."
  }
}

run "critical_lake_geo_redundant" {
  command = plan
  variables {
    tags    = { app-code = "doca", owner = "doca-owners", "backup-tier" = "tier-critical" }
    regions = ["sydney", "melbourne"]
  }
  assert {
    condition     = output.lake.replication == "GZRS"
    error_message = "Critical lakes replicate to Melbourne."
  }
}
