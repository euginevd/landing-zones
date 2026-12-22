# Foundry Agent Service, standard setup (docs/spec/azure.md section 11): the team's own storage, search and
# thread store behind private endpoints, models reached only through the platform AI gateway.

variable "agents" {
  description = "Runtime identity the agents run as, from the subscription part's agents output. Null for apps without agents."
  type = object({
    runtime_identity_id = string
    gateway_client_id   = string
  })
  default = null
}

data "terraform_remote_state" "network" {
  count   = var.agents == null ? 0 : 1
  backend = "azurerm"
  config  = merge(module.config.state, { key = "${module.config.state_key}/50-network/sydney.tfstate" })
}

data "azurerm_virtual_network" "team" {
  count               = var.agents == null ? 0 : 1
  name                = "vnet-${module.naming.account}"
  resource_group_name = "rg-${module.naming.account}-network"
}

locals {
  ai       = var.agents != null
  ai_name  = replace(module.naming.prefix, "-", "")
  zones    = local.ai ? data.terraform_remote_state.network[0].outputs.core.private_dns_zone_ids : {}
  team_net = local.ai ? data.azurerm_virtual_network.team[0].address_space[0] : null
  # Private endpoints for the account and each standard-setup store: zone names and subresource.
  ai_endpoints = local.ai ? {
    foundry = { id = azurerm_cognitive_account.foundry[0].id, sub = "account", zones = ["privatelink.cognitiveservices.azure.com", "privatelink.openai.azure.com", "privatelink.services.ai.azure.com"] }
    storage = { id = azurerm_storage_account.agents[0].id, sub = "blob", zones = ["privatelink.blob.core.windows.net"] }
    search  = { id = azurerm_search_service.agents[0].id, sub = "searchService", zones = ["privatelink.search.windows.net"] }
    cosmos  = { id = azurerm_cosmosdb_account.agents[0].id, sub = "Sql", zones = ["privatelink.documents.azure.com"] }
    vault   = { id = azurerm_key_vault.ai[0].id, sub = "vault", zones = ["privatelink.vaultcore.azure.net"] }
  } : {}
  # Data roles the agents' identity needs on the stores (Foundry standard setup).
  ai_roles = local.ai ? {
    blob   = { scope = azurerm_storage_account.agents[0].id, role = "Storage Blob Data Contributor" }
    index  = { scope = azurerm_search_service.agents[0].id, role = "Search Index Data Contributor" }
    search = { scope = azurerm_search_service.agents[0].id, role = "Search Service Contributor" }
    cosmos = { scope = azurerm_cosmosdb_account.agents[0].id, role = "Cosmos DB Operator" }
  } : {}
}

resource "azurerm_subnet" "agents" {
  count                = local.ai ? 1 : 0
  name                 = "snet-agents"
  resource_group_name  = "rg-${module.naming.account}-network"
  virtual_network_name = data.azurerm_virtual_network.team[0].name
  address_prefixes     = [cidrsubnet(local.team_net, 2, 0)]
  delegation {
    name = "agents"
    service_delegation {
      name = "Microsoft.App/environments"
    }
  }
}

resource "azurerm_subnet" "pe" {
  count                             = local.ai ? 1 : 0
  name                              = "snet-pe"
  resource_group_name               = "rg-${module.naming.account}-network"
  virtual_network_name              = data.azurerm_virtual_network.team[0].name
  address_prefixes                  = [cidrsubnet(local.team_net, 2, 1)]
  private_endpoint_network_policies = "Enabled"
}

# Customer-managed keys for the account and stores.
resource "azurerm_user_assigned_identity" "cmk" {
  count               = local.ai ? 1 : 0
  name                = "id-${module.naming.prefix}-cmk"
  resource_group_name = local.platform_rg.name
  location            = local.location
  tags                = var.tags
}

resource "azurerm_key_vault" "ai" {
  count                         = local.ai ? 1 : 0
  name                          = substr("kv-${local.ai_name}ai", 0, 24)
  resource_group_name           = local.platform_rg.name
  location                      = local.location
  tenant_id                     = module.config.tenant_id
  sku_name                      = "premium"
  rbac_authorization_enabled    = true
  purge_protection_enabled      = true
  soft_delete_retention_days    = 90
  public_network_access_enabled = false
  network_acls {
    default_action = "Deny"
    bypass         = "AzureServices"
  }
  tags = var.tags
}

resource "azurerm_role_assignment" "cmk" {
  count                = local.ai ? 1 : 0
  scope                = azurerm_key_vault.ai[0].id
  role_definition_name = "Key Vault Crypto Service Encryption User"
  principal_id         = azurerm_user_assigned_identity.cmk[0].principal_id
  principal_type       = "ServicePrincipal"
}

# nosemgrep: terraform.azure.security.azure-key-no-expiration-date.azure-key-no-expiration-date, terraform.azure.security.keyvault.keyvault-ensure-key-expires.keyvault-ensure-key-expires -- rotation_policy expires and rotates it; a fixed date would fight rotation
resource "azurerm_key_vault_key" "ai" {
  for_each     = local.ai ? toset(["foundry", "storage", "cosmos"]) : toset([])
  name         = "cmk-${each.key}"
  key_vault_id = azurerm_key_vault.ai[0].id
  key_type     = "RSA-HSM"
  key_size     = 3072
  key_opts     = ["wrapKey", "unwrapKey"]
  rotation_policy {
    expire_after         = "P2Y"
    notify_before_expiry = "P30D"
    automatic {
      time_before_expiry = "P60D"
    }
  }
}

resource "azurerm_cognitive_account" "foundry" {
  count                              = local.ai ? 1 : 0
  name                               = "ais-${module.naming.prefix}"
  custom_subdomain_name              = "reef-${module.naming.prefix}"
  resource_group_name                = local.platform_rg.name
  location                           = local.location
  kind                               = "AIServices"
  sku_name                           = "S0"
  project_management_enabled         = true
  local_auth_enabled                 = false
  public_network_access_enabled      = false
  outbound_network_access_restricted = true
  network_acls {
    default_action = "Deny"
    bypass         = "AzureServices"
  }
  network_injection {
    scenario  = "agent"
    subnet_id = azurerm_subnet.agents[0].id
  }
  identity {
    type         = "UserAssigned"
    identity_ids = [azurerm_user_assigned_identity.cmk[0].id]
  }
  customer_managed_key {
    key_vault_key_id   = azurerm_key_vault_key.ai["foundry"].versionless_id
    identity_client_id = azurerm_user_assigned_identity.cmk[0].client_id
  }
  tags       = var.tags
  depends_on = [azurerm_role_assignment.cmk]
}

resource "azurerm_cognitive_account_project" "agents" {
  count                = local.ai ? 1 : 0
  name                 = module.naming.prefix
  display_name         = "${var.app} ${var.environment}"
  cognitive_account_id = azurerm_cognitive_account.foundry[0].id
  location             = local.location
  identity {
    type         = "UserAssigned"
    identity_ids = [var.agents.runtime_identity_id]
  }
  tags = var.tags
}

resource "azurerm_storage_account" "agents" {
  count                           = local.ai ? 1 : 0
  name                            = substr("st${local.ai_name}ag", 0, 24)
  resource_group_name             = local.platform_rg.name
  location                        = local.location
  account_tier                    = "Standard"
  account_replication_type        = "ZRS"
  min_tls_version                 = "TLS1_2"
  shared_access_key_enabled       = false
  allow_nested_items_to_be_public = false
  public_network_access           = "Disabled"
  identity {
    type         = "UserAssigned"
    identity_ids = [azurerm_user_assigned_identity.cmk[0].id]
  }
  customer_managed_key {
    key_vault_key_id          = azurerm_key_vault_key.ai["storage"].versionless_id
    user_assigned_identity_id = azurerm_user_assigned_identity.cmk[0].id
  }
  network_rules {
    default_action = "Deny"
    bypass         = ["AzureServices"]
  }
  tags       = var.tags
  depends_on = [azurerm_role_assignment.cmk]
}

resource "azurerm_search_service" "agents" {
  count                                    = local.ai ? 1 : 0
  name                                     = "srch-${module.naming.prefix}"
  resource_group_name                      = local.platform_rg.name
  location                                 = local.location
  sku                                      = "standard"
  local_authentication_enabled             = false
  public_network_access_enabled            = false
  customer_managed_key_enforcement_enabled = true
  tags                                     = var.tags
}

resource "azurerm_cosmosdb_account" "agents" {
  count                         = local.ai ? 1 : 0
  name                          = "cosmos-${module.naming.prefix}"
  resource_group_name           = local.platform_rg.name
  location                      = local.location
  offer_type                    = "Standard"
  local_authentication_enabled  = false
  public_network_access_enabled = false
  key_vault_key_id              = azurerm_key_vault_key.ai["cosmos"].versionless_id
  default_identity_type         = "UserAssignedIdentity=${azurerm_user_assigned_identity.cmk[0].id}"
  identity {
    type         = "UserAssigned"
    identity_ids = [azurerm_user_assigned_identity.cmk[0].id]
  }
  consistency_policy {
    consistency_level = "Session"
  }
  automatic_failover_enabled = length(local.recovery_locations) > 0
  geo_location {
    location          = local.location
    failover_priority = 0
    zone_redundant    = true
  }
  # Critical apps keep agent threads in the recovery region too.
  dynamic "geo_location" {
    for_each = local.recovery_locations
    content {
      location          = geo_location.value
      failover_priority = geo_location.key + 1
      zone_redundant    = false
    }
  }
  tags       = var.tags
  depends_on = [azurerm_role_assignment.cmk]
}

resource "azurerm_private_endpoint" "ai" {
  for_each            = local.ai_endpoints
  name                = "pe-${module.naming.prefix}-${each.key}"
  resource_group_name = local.platform_rg.name
  location            = local.location
  subnet_id           = azurerm_subnet.pe[0].id
  private_service_connection {
    name                           = each.key
    is_manual_connection           = false
    private_connection_resource_id = each.value.id
    subresource_names              = [each.value.sub]
  }
  private_dns_zone_group {
    name                 = "default"
    private_dns_zone_ids = [for z in each.value.zones : local.zones[z]]
  }
  tags = var.tags
}

data "azurerm_user_assigned_identity" "runtime" {
  count               = local.ai ? 1 : 0
  name                = "id-${module.naming.account}-agents"
  resource_group_name = "rg-${module.naming.account}-deploy"
}

resource "azurerm_role_assignment" "agents" {
  for_each             = local.ai_roles
  scope                = each.value.scope
  role_definition_name = each.value.role
  principal_id         = data.azurerm_user_assigned_identity.runtime[0].principal_id
  principal_type       = "ServicePrincipal"
}

# Standard setup: the project's connections to its own stores, and the capability host that uses them.
resource "azapi_resource" "connection" {
  for_each = local.ai ? {
    storage = { category = "AzureStorageAccount", target = "https://${azurerm_storage_account.agents[0].name}.blob.core.windows.net", id = azurerm_storage_account.agents[0].id }
    search  = { category = "CognitiveSearch", target = "https://${azurerm_search_service.agents[0].name}.search.windows.net", id = azurerm_search_service.agents[0].id }
    cosmos  = { category = "CosmosDB", target = "https://${azurerm_cosmosdb_account.agents[0].name}.documents.azure.com:443/", id = azurerm_cosmosdb_account.agents[0].id }
  } : {}
  type      = "Microsoft.CognitiveServices/accounts/projects/connections@2025-06-01"
  name      = each.key
  parent_id = azurerm_cognitive_account_project.agents[0].id
  body = {
    properties = {
      category = each.value.category
      target   = each.value.target
      authType = "AAD"
      metadata = { ApiType = "Azure", ResourceId = each.value.id, location = local.location }
    }
  }
}

# Models come only from the platform AI gateway, called as the agents' runtime identity.
resource "azapi_resource" "gateway" {
  count     = local.ai ? 1 : 0
  type      = "Microsoft.CognitiveServices/accounts/projects/connections@2025-06-01"
  name      = "ai-gateway"
  parent_id = azurerm_cognitive_account_project.agents[0].id
  body = {
    properties = {
      category = "ApiManagement"
      target   = data.terraform_remote_state.network[0].outputs.ai_gateway.url
      authType = "AAD"
      metadata = { deploymentInPath = "true", inferenceAPIVersion = "2024-10-21" }
    }
  }
}

resource "azapi_resource" "capability_host" {
  count     = local.ai ? 1 : 0
  type      = "Microsoft.CognitiveServices/accounts/projects/capabilityHosts@2025-06-01"
  name      = "agents"
  parent_id = azurerm_cognitive_account_project.agents[0].id
  body = {
    properties = {
      storageConnections       = [azapi_resource.connection["storage"].name]
      vectorStoreConnections   = [azapi_resource.connection["search"].name]
      threadStorageConnections = [azapi_resource.connection["cosmos"].name]
    }
  }
  depends_on = [azurerm_role_assignment.agents, azurerm_private_endpoint.ai]
}

# Agent and model logs to the platform operations workspace, and on to Datadog.
resource "azurerm_monitor_diagnostic_setting" "foundry" {
  count                          = local.ai ? 1 : 0
  name                           = "to-law"
  target_resource_id             = azurerm_cognitive_account.foundry[0].id
  log_analytics_workspace_id     = var.log_analytics_workspace_id
  log_analytics_destination_type = "Dedicated"
  enabled_log {
    category_group = "allLogs"
  }
  enabled_metric {
    category = "AllMetrics"
  }
}

output "agents" {
  description = "Foundry project, its private stores and the gateway it uses for models."
  value = local.ai ? {
    project       = azurerm_cognitive_account_project.agents[0].id
    local_auth    = azurerm_cognitive_account.foundry[0].local_auth_enabled
    public_access = azurerm_cognitive_account.foundry[0].public_network_access_enabled
    injected      = azurerm_cognitive_account.foundry[0].network_injection[0].scenario
    endpoints     = keys(azurerm_private_endpoint.ai)
    gateway       = azapi_resource.gateway[0].body.properties.target
    stores        = azapi_resource.capability_host[0].body.properties
  } : null
}
