mock_provider "azurerm" {
  source = "../../../../tests/modules/mocks/azurerm"
}
mock_provider "github" {}
mock_provider "azapi" {
  source = "../../../../tests/modules/mocks/azapi"
}

override_data {
  target = module.base.data.azurerm_virtual_network.team[0]
  values = { name = "vnet-frda-prod", address_space = ["10.96.8.0/22"] }
}

override_data {
  target = module.base.data.terraform_remote_state.network[0]
  values = { outputs = { core = { private_dns_zone_ids = { for z in ["privatelink.azurewebsites.net"] :
  z => "/subscriptions/00000000-0000-0000-0000-000000000102/resourceGroups/rg-lz-dns-syd/providers/Microsoft.Network/privateDnsZones/${z}" } } } }
}

variables {
  app              = "frda"
  environment      = "prod"
  region           = "sydney"
  subscription_id  = "00000000-0000-0000-0000-000000000201"
  deploy_client_id = "00000000-0000-0000-0000-0000000002c1"
  tags             = { app-code = "frda", owner = "frda-owners", "backup-tier" = "tier-standard" }
  owns_repo        = true
  team_slug        = "frda"
  environments     = ["dev", "prod"]
  template_values = {
    repo  = "frda", app = "frda", ticket = "RITM0012403"
    cloud = "azure", environments = "dev, prod", cost_centre = "cc-4610", data_class = "confidential"
  }
}

# Issue 215 done when (part): a web-app request vends an internal app, private in and out.
run "internal_web_app" {
  command = apply
  assert {
    condition     = !output.web.public_access && output.web.https_only && output.web.route_all && output.web.min_tls == "1.2"
    error_message = "The app takes HTTPS only through its private endpoint, and all its outbound traffic goes through the VNet."
  }
  assert {
    condition     = toset(output.web.endpoints) == toset(["sites"]) && azurerm_subnet.web.address_prefixes[0] == "10.96.8.0/24"
    error_message = "Inbound is a private endpoint; outbound uses its own delegated subnet in the team VNet."
  }
  assert {
    condition     = output.repo.variables.WEB_APP_NAME == "app-frda-prod-syd" && output.state_backend.use_oidc
    error_message = "The team repo gets the app's name and deploys with OIDC."
  }
  assert {
    condition     = output.web.workers == 1 && !output.web.zonal
    error_message = "Standard workloads run one worker."
  }
}

run "critical_web_app_zone_redundant" {
  command = plan
  variables {
    tags    = { app-code = "frda", owner = "frda-owners", "backup-tier" = "tier-critical" }
    regions = ["sydney", "melbourne"]
  }
  assert {
    condition     = output.web.workers == 3 && output.web.zonal
    error_message = "Critical and important apps spread three workers across zones."
  }
}
