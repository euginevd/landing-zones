# Shared AI gateway in infra-ai-platform (docs/spec/azure.md section 11): APIM in front of regional model deployments.

locals {
  name        = "lz-ai-${var.code}"
  codes       = keys(var.model_locations)
  primary     = contains(local.codes, var.code) ? var.code : local.codes[0]
  secondary   = try([for c in local.codes : c if c != local.primary][0], local.primary)
  deployments = { for p in setproduct(local.codes, keys(var.models)) : "${p[0]}/${p[1]}" => { code = p[0], name = p[1], model = var.models[p[1]] } }
  ai_zones    = ["privatelink.cognitiveservices.azure.com", "privatelink.openai.azure.com", "privatelink.services.ai.azure.com"]
  harms       = ["Hate", "Sexual", "Violence", "Selfharm"]
  # Content Safety on every model: harm categories both ways, prompt shields, protected material.
  content_filters = concat(
    [for p in setproduct(local.harms, ["Prompt", "Completion"]) : { name = p[0], source = p[1], threshold = var.content_filter_threshold }],
    [for f in ["Jailbreak", "Indirect Attack"] : { name = f, source = "Prompt", threshold = null }],
    [for f in ["Protected Material Text", "Protected Material Code"] : { name = f, source = "Completion", threshold = null }],
  )
}

resource "azurerm_resource_group" "this" {
  name     = "rg-${local.name}"
  location = var.location
  tags     = var.tags
}

resource "azurerm_management_lock" "rg" {
  name       = "platform"
  scope      = azurerm_resource_group.this.id
  lock_level = "CanNotDelete"
  notes      = "Platform resource: change through the landing-zones repo."
}

resource "azurerm_user_assigned_identity" "this" {
  name                = "id-${local.name}"
  resource_group_name = azurerm_resource_group.this.name
  location            = var.location
  tags                = var.tags
}

# Network: APIM in internal mode, and private endpoints for the model accounts and key vault.
resource "azurerm_virtual_network" "this" {
  name                = "vnet-${local.name}"
  resource_group_name = azurerm_resource_group.this.name
  location            = var.location
  address_space       = [var.vnet_prefix]
  dns_servers         = var.dns_servers
  tags                = var.tags
}

resource "azurerm_subnet" "apim" {
  name                 = "snet-apim"
  resource_group_name  = azurerm_resource_group.this.name
  virtual_network_name = azurerm_virtual_network.this.name
  address_prefixes     = [cidrsubnet(var.vnet_prefix, 3, 0)]
}

resource "azurerm_subnet" "pe" {
  name                              = "snet-pe"
  resource_group_name               = azurerm_resource_group.this.name
  virtual_network_name              = azurerm_virtual_network.this.name
  address_prefixes                  = [cidrsubnet(var.vnet_prefix, 3, 1)]
  private_endpoint_network_policies = "Enabled"
}

# The model accounts and key vault take HTTPS from the group's network only.
resource "azurerm_network_security_group" "pe" {
  name                = "nsg-${local.name}-pe"
  resource_group_name = azurerm_resource_group.this.name
  location            = var.location
  tags                = var.tags

  security_rule {
    name                       = "allow-https-in"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    source_address_prefix      = var.reef_range
    destination_port_range     = "443"
    destination_address_prefix = cidrsubnet(var.vnet_prefix, 3, 1)
  }
  security_rule {
    name                       = "deny-in"
    priority                   = 4096
    direction                  = "Inbound"
    access                     = "Deny"
    protocol                   = "*"
    source_port_range          = "*"
    source_address_prefix      = "*"
    destination_port_range     = "*"
    destination_address_prefix = "*"
  }
}

resource "azurerm_subnet_network_security_group_association" "pe" {
  subnet_id                 = azurerm_subnet.pe.id
  network_security_group_id = azurerm_network_security_group.pe.id
}

resource "azurerm_network_security_group" "apim" {
  name                = "nsg-${local.name}-apim"
  resource_group_name = azurerm_resource_group.this.name
  location            = var.location
  tags                = var.tags

  dynamic "security_rule" {
    for_each = {
      mgmt     = { priority = 100, direction = "Inbound", source = "ApiManagement", dest = "VirtualNetwork", ports = ["3443"] }
      lb       = { priority = 110, direction = "Inbound", source = "AzureLoadBalancer", dest = "VirtualNetwork", ports = ["6390"] }
      callers  = { priority = 120, direction = "Inbound", source = "VirtualNetwork", dest = "VirtualNetwork", ports = ["443"] }
      storage  = { priority = 100, direction = "Outbound", source = "VirtualNetwork", dest = "Storage", ports = ["443"] }
      sql      = { priority = 110, direction = "Outbound", source = "VirtualNetwork", dest = "Sql", ports = ["1433"] }
      keyvault = { priority = 120, direction = "Outbound", source = "VirtualNetwork", dest = "AzureKeyVault", ports = ["443"] }
      monitor  = { priority = 130, direction = "Outbound", source = "VirtualNetwork", dest = "AzureMonitor", ports = ["443", "1886"] }
    }
    content {
      name                       = "allow-${security_rule.key}"
      priority                   = security_rule.value.priority
      direction                  = security_rule.value.direction
      access                     = "Allow"
      protocol                   = "Tcp"
      source_port_range          = "*"
      destination_port_ranges    = security_rule.value.ports
      source_address_prefix      = security_rule.value.source
      destination_address_prefix = security_rule.value.dest
    }
  }
}

resource "azurerm_subnet_network_security_group_association" "apim" {
  subnet_id                 = azurerm_subnet.apim.id
  network_security_group_id = azurerm_network_security_group.apim.id
}

# The gateway's own APIM hostnames resolve privately through the regional resolver.
resource "azurerm_private_dns_zone" "apim" {
  name                = "azure-api.net"
  resource_group_name = azurerm_resource_group.this.name
  tags                = var.tags
}

resource "azurerm_private_dns_a_record" "apim" {
  for_each            = toset(["apim-${local.name}", "apim-${local.name}.management", "apim-${local.name}.developer"])
  name                = each.key
  private_dns_zone_id = azurerm_private_dns_zone.apim.id
  ttl                 = 300
  records             = azurerm_api_management.this.private_ip_addresses
}

# Customer-managed keys for the model accounts.
resource "azurerm_key_vault" "this" {
  name                          = "kv-${local.name}"
  resource_group_name           = azurerm_resource_group.this.name
  location                      = var.location
  tenant_id                     = var.tenant_id
  sku_name                      = "premium"
  rbac_authorization_enabled    = true
  purge_protection_enabled      = true
  soft_delete_retention_days    = 90
  public_network_access_enabled = length(var.setup_ips) > 0
  network_acls {
    default_action = "Deny"
    bypass         = "AzureServices"
    ip_rules       = var.setup_ips
  }
  tags = var.tags
}

resource "azurerm_role_assignment" "cmk" {
  scope                = azurerm_key_vault.this.id
  role_definition_name = "Key Vault Crypto Service Encryption User"
  principal_id         = azurerm_user_assigned_identity.this.principal_id
  principal_type       = "ServicePrincipal"
}

# nosemgrep: terraform.azure.security.azure-key-no-expiration-date.azure-key-no-expiration-date, terraform.azure.security.keyvault.keyvault-ensure-key-expires.keyvault-ensure-key-expires -- rotation_policy expires and rotates it; a fixed date would fight rotation
resource "azurerm_key_vault_key" "cmk" {
  for_each     = var.model_locations
  name         = "cmk-ai-${each.key}"
  key_vault_id = azurerm_key_vault.this.id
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

resource "azurerm_private_endpoint" "kv" {
  name                = "pe-kv-${local.name}"
  resource_group_name = azurerm_resource_group.this.name
  location            = var.location
  subnet_id           = azurerm_subnet.pe.id
  private_service_connection {
    name                           = "kv"
    is_manual_connection           = false
    private_connection_resource_id = azurerm_key_vault.this.id
    subresource_names              = ["vault"]
  }
  private_dns_zone_group {
    name                 = "default"
    private_dns_zone_ids = [var.private_dns_zone_ids["privatelink.vaultcore.azure.net"]]
  }
  tags = var.tags
}

# Model accounts: no keys, no public access, regional deployments behind Content Safety.
resource "azurerm_cognitive_account" "this" {
  for_each                           = var.model_locations
  name                               = "ais-lz-ai-${each.key}"
  custom_subdomain_name              = "reef-lz-ai-${each.key}"
  resource_group_name                = azurerm_resource_group.this.name
  location                           = each.value
  kind                               = "AIServices"
  sku_name                           = "S0"
  local_auth_enabled                 = false
  public_network_access_enabled      = false
  outbound_network_access_restricted = true
  network_acls {
    default_action = "Deny"
    bypass         = "AzureServices"
  }
  identity {
    type         = "UserAssigned"
    identity_ids = [azurerm_user_assigned_identity.this.id]
  }
  customer_managed_key {
    key_vault_key_id   = azurerm_key_vault_key.cmk[each.key].versionless_id
    identity_client_id = azurerm_user_assigned_identity.this.client_id
  }
  tags       = var.tags
  depends_on = [azurerm_role_assignment.cmk]
}

resource "azurerm_cognitive_account_rai_policy" "default" {
  for_each             = azurerm_cognitive_account.this
  name                 = "lz-default"
  cognitive_account_id = each.value.id
  base_policy_name     = "Microsoft.DefaultV2"
  mode                 = "Blocking"
  dynamic "content_filter" {
    for_each = local.content_filters
    content {
      name               = content_filter.value.name
      source             = content_filter.value.source
      filter_enabled     = true
      block_enabled      = true
      severity_threshold = content_filter.value.threshold
    }
  }
}

resource "azurerm_cognitive_deployment" "this" {
  for_each               = local.deployments
  name                   = each.value.name
  cognitive_account_id   = azurerm_cognitive_account.this[each.value.code].id
  rai_policy_name        = azurerm_cognitive_account_rai_policy.default[each.value.code].name
  version_upgrade_option = "NoAutoUpgrade"
  model {
    format  = each.value.model.format
    name    = each.value.model.model
    version = each.value.model.version
  }
  sku {
    name     = each.value.model.sku
    capacity = each.value.model.capacity
  }
}

resource "azurerm_private_endpoint" "ai" {
  for_each            = azurerm_cognitive_account.this
  name                = "pe-${each.value.name}"
  resource_group_name = azurerm_resource_group.this.name
  location            = var.location
  subnet_id           = azurerm_subnet.pe.id
  private_service_connection {
    name                           = "account"
    is_manual_connection           = false
    private_connection_resource_id = each.value.id
    subresource_names              = ["account"]
  }
  private_dns_zone_group {
    name                 = "default"
    private_dns_zone_ids = [for z in local.ai_zones : var.private_dns_zone_ids[z]]
  }
  tags = var.tags
}

# The gateway calls the models as itself.
resource "azurerm_role_assignment" "openai_user" {
  for_each             = azurerm_cognitive_account.this
  scope                = each.value.id
  role_definition_name = "Cognitive Services OpenAI User"
  principal_id         = azurerm_user_assigned_identity.this.principal_id
  principal_type       = "ServicePrincipal"
}

resource "azurerm_api_management" "this" {
  name                 = "apim-${local.name}"
  resource_group_name  = azurerm_resource_group.this.name
  location             = var.location
  publisher_name       = "Group AI platform"
  publisher_email      = var.publisher_email
  sku_name             = "Premium_2"
  zones                = ["1", "2"]
  virtual_network_type = "Internal"
  min_api_version      = "2021-08-01"
  virtual_network_configuration {
    subnet_id = azurerm_subnet.apim.id
  }
  identity {
    type         = "UserAssigned"
    identity_ids = [azurerm_user_assigned_identity.this.id]
  }
  security {
    tls_rsa_with_aes128_cbc_sha_ciphers_enabled = false
    tls_rsa_with_aes256_cbc_sha_ciphers_enabled = false
    triple_des_ciphers_enabled                  = false
    backend_ssl30_enabled                       = false
    backend_tls10_enabled                       = false
    backend_tls11_enabled                       = false
    frontend_ssl30_enabled                      = false
    frontend_tls10_enabled                      = false
    frontend_tls11_enabled                      = false
  }
  tags       = var.tags
  depends_on = [azurerm_subnet_network_security_group_association.apim]
}

resource "azurerm_api_management_backend" "model" {
  for_each            = azurerm_cognitive_account.this
  name                = "aoai-${each.key}"
  resource_group_name = azurerm_resource_group.this.name
  api_management_name = azurerm_api_management.this.name
  protocol            = "http"
  url                 = "https://${each.value.custom_subdomain_name}.openai.azure.com/openai"
  tls {
    validate_certificate_chain = true
    validate_certificate_name  = true
  }
  circuit_breaker_rule {
    name                       = "throttled"
    trip_duration              = "PT1M"
    accept_retry_after_enabled = true
    failure_condition {
      count             = 3
      interval_duration = "PT1M"
      status_code_range {
        min = 429
        max = 429
      }
    }
  }
}

resource "azurerm_api_management_api" "openai" {
  name                  = "azure-openai"
  resource_group_name   = azurerm_resource_group.this.name
  api_management_name   = azurerm_api_management.this.name
  display_name          = "Azure OpenAI"
  revision              = "1"
  path                  = "openai"
  protocols             = ["https"]
  subscription_required = false
}

resource "azurerm_api_management_api_operation" "deployments" {
  operation_id        = "deployments"
  api_name            = azurerm_api_management_api.openai.name
  api_management_name = azurerm_api_management.this.name
  resource_group_name = azurerm_resource_group.this.name
  display_name        = "Deployment calls"
  method              = "POST"
  url_template        = "/deployments/{deployment-id}/*"
  template_parameter {
    name     = "deployment-id"
    type     = "string"
    required = true
  }
}

# Suspended teams drop out of the token check, so their agents get 401 (GR-13 kill switch).
locals {
  active_teams = { for k, t in var.teams : k => t if !t.suspended }
}

resource "azurerm_api_management_api_policy" "openai" {
  api_name            = azurerm_api_management_api.openai.name
  api_management_name = azurerm_api_management.this.name
  resource_group_name = azurerm_resource_group.this.name
  xml_content = templatefile("${path.module}/policies/api.xml.tftpl", {
    tenant_id  = var.tenant_id
    client_id  = azurerm_user_assigned_identity.this.client_id
    client_ids = distinct(flatten([for t in values(local.active_teams) : t.client_ids]))
    teams      = local.active_teams
    primary    = azurerm_api_management_backend.model[local.primary].name
    secondary  = azurerm_api_management_backend.model[local.secondary].name
  })
  lifecycle {
    precondition {
      condition     = alltrue([for t in values(var.teams) : alltrue([for d in t.deployments : contains(keys(var.models), d)])])
      error_message = "Teams can only be given approved model deployments."
    }
  }
}

# Logs to the operations workspace, and on to Datadog from there.
resource "azurerm_monitor_diagnostic_setting" "this" {
  for_each                       = merge({ apim = azurerm_api_management.this.id }, { for k, a in azurerm_cognitive_account.this : "ai-${k}" => a.id })
  name                           = "to-law"
  target_resource_id             = each.value
  log_analytics_workspace_id     = var.log_analytics_workspace_id
  log_analytics_destination_type = "Dedicated"
  enabled_log {
    category_group = "allLogs"
  }
  enabled_metric {
    category = "AllMetrics"
  }
}

# Defender for AI services threat protection on the AI platform subscription, with prompt evidence for Sentinel.
resource "azurerm_security_center_subscription_pricing" "ai" {
  resource_type = "AI"
  tier          = "Standard"
  extension {
    name = "AIPromptEvidence"
  }
}
