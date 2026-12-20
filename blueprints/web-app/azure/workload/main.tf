# Web app blueprint, workload part: the shared base plus an internal App Service web app, private in and out.

module "naming" {
  source      = "../../../../modules/shared/naming"
  app         = var.app
  environment = var.environment
  region      = var.region
}

locals {
  critical = contains(["tier-critical", "tier-important"], var.tags["backup-tier"])
  stack    = split("|", var.runtime)
}

module "base" {
  source           = "../../../base/azure/workload"
  app              = var.app
  environment      = var.environment
  region           = var.region
  regions          = var.regions
  subscription_id  = var.subscription_id
  deploy_client_id = var.deploy_client_id
  tags             = var.tags
  owns_repo        = var.owns_repo
  team_slug        = var.team_slug
  environments     = var.environments
  template_values  = var.template_values
  extra_repo_variables = {
    WEB_APP_NAME       = "app-${module.naming.prefix}"
    WEB_RESOURCE_GROUP = "rg-${module.naming.prefix}-platform"
  }
  private_network = true
  private_endpoints = {
    sites = { id = azurerm_linux_web_app.this.id, sub = "sites", zones = ["privatelink.azurewebsites.net"] }
  }
}

# Outbound traffic leaves through the team VNet and the hub firewall.
resource "azurerm_subnet" "web" {
  name                 = "snet-web"
  resource_group_name  = module.base.team_network.resource_group
  virtual_network_name = module.base.team_network.name
  address_prefixes     = [cidrsubnet(module.base.team_network.address_space, 2, 0)]
  delegation {
    name = "web"
    service_delegation {
      name = "Microsoft.Web/serverFarms"
    }
  }
}

resource "azurerm_service_plan" "this" {
  name                   = "asp-${module.naming.prefix}"
  resource_group_name    = module.base.resource_group.name
  location               = module.base.location
  os_type                = "Linux"
  sku_name               = var.plan_sku
  worker_count           = local.critical ? 3 : 1
  zone_balancing_enabled = local.critical
  tags                   = var.tags
}

resource "azurerm_linux_web_app" "this" {
  name                                           = "app-${module.naming.prefix}"
  resource_group_name                            = module.base.resource_group.name
  location                                       = module.base.location
  service_plan_id                                = azurerm_service_plan.this.id
  https_only                                     = true
  public_network_access_enabled                  = false
  virtual_network_subnet_id                      = azurerm_subnet.web.id
  client_certificate_enabled                     = false
  ftp_publish_basic_authentication_enabled       = false
  webdeploy_publish_basic_authentication_enabled = false
  identity {
    type = "SystemAssigned"
  }
  site_config {
    always_on                         = true
    minimum_tls_version               = "1.2"
    ftps_state                        = "Disabled"
    http2_enabled                     = true
    vnet_route_all_enabled            = true
    health_check_path                 = "/health"
    health_check_eviction_time_in_min = 5
    application_stack {
      dotnet_version = local.stack[0] == "DOTNETCORE" ? local.stack[1] : null
      node_version   = local.stack[0] == "NODE" ? local.stack[1] : null
      python_version = local.stack[0] == "PYTHON" ? local.stack[1] : null
      java_version   = local.stack[0] == "JAVA" ? local.stack[1] : null
    }
  }
  tags = var.tags
  lifecycle {
    ignore_changes = [site_config[0].application_stack, app_settings]
  }
}

# The team's pipeline deploys the code; nothing else may change the app.
resource "azurerm_role_assignment" "deploy_web" {
  scope                = azurerm_linux_web_app.this.id
  role_definition_name = "Website Contributor"
  principal_id         = data.azurerm_user_assigned_identity.deploy.principal_id
  principal_type       = "ServicePrincipal"
}

data "azurerm_user_assigned_identity" "deploy" {
  name                = "id-${module.naming.account}-deploy"
  resource_group_name = "rg-${module.naming.account}-deploy"
}
