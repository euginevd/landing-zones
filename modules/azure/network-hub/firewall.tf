locals {
  azure_fw    = var.firewall.type == "azure"
  firewall_id = local.azure_fw ? azurerm_firewall.this[0].id : azurerm_palo_alto_virtual_network_appliance.this[0].id
  # Prod and nonprod never talk directly, in either direction.
  prod_nonprod = [var.environments.prod, var.environments.nonprod]
}

resource "azurerm_firewall_policy" "this" {
  count                    = local.azure_fw ? 1 : 0
  name                     = "afwp-lz-${var.code}"
  resource_group_name      = azurerm_resource_group.hub.name
  location                 = var.location
  sku                      = "Premium"
  threat_intelligence_mode = "Deny"
  tags                     = var.tags

  # DNS proxy, so DNS filtering covers every spoke (docs/spec/network.md section 5).
  dns {
    proxy_enabled = true
    servers       = [azurerm_private_dns_resolver_inbound_endpoint.this.ip_configurations[0].private_ip_address]
  }
  intrusion_detection {
    mode = "Deny"
  }
  insights {
    enabled                            = true
    default_log_analytics_workspace_id = var.log_analytics_workspace_id
    retention_in_days                  = 90
  }
}

resource "azurerm_firewall_policy_rule_collection_group" "baseline" {
  count              = local.azure_fw ? 1 : 0
  name               = "rcg-lz-baseline"
  firewall_policy_id = azurerm_firewall_policy.this[0].id
  priority           = 100

  network_rule_collection {
    name     = "deny-prod-nonprod"
    priority = 100
    action   = "Deny"
    rule {
      name                  = "prod-nonprod"
      protocols             = ["Any"]
      source_addresses      = local.prod_nonprod
      destination_addresses = local.prod_nonprod
      destination_ports     = ["*"]
    }
  }

  network_rule_collection {
    name     = "allow-platform"
    priority = 200
    action   = "Allow"
    rule {
      name                  = "dns-to-resolver"
      protocols             = ["UDP", "TCP"]
      source_addresses      = [var.region_block]
      destination_addresses = [var.dns_prefix]
      destination_ports     = ["53"]
    }
    rule {
      name                  = "shared-services"
      protocols             = ["TCP"]
      source_addresses      = [var.region_block]
      destination_addresses = [var.environments.shared]
      destination_ports     = ["443"]
    }
  }

  application_rule_collection {
    name     = "allow-egress"
    priority = 300
    action   = "Allow"
    rule {
      name                  = "platform-updates"
      source_addresses      = [var.region_block]
      destination_fqdn_tags = ["WindowsUpdate", "WindowsDiagnostics", "AzureBackup", "AzureKubernetesService"]
    }
    dynamic "rule" {
      for_each = length(var.firewall.allowed_fqdns) > 0 ? [1] : []
      content {
        name              = "approved-fqdns"
        source_addresses  = [var.region_block]
        destination_fqdns = var.firewall.allowed_fqdns
        protocols {
          type = "Https"
          port = 443
        }
      }
    }
  }
}

resource "azurerm_firewall" "this" {
  count               = local.azure_fw ? 1 : 0
  name                = "afw-lz-${var.code}"
  resource_group_name = azurerm_resource_group.hub.name
  location            = var.location
  sku_name            = "AZFW_Hub"
  sku_tier            = "Premium"
  firewall_policy_id  = azurerm_firewall_policy.this[0].id
  zones               = ["1", "2", "3"]
  tags                = var.tags
  virtual_hub {
    virtual_hub_id  = azurerm_virtual_hub.this.id
    public_ip_count = 2
  }
}

resource "azurerm_monitor_diagnostic_setting" "firewall" {
  count                          = local.azure_fw ? 1 : 0
  name                           = "lz-firewall-logs"
  target_resource_id             = azurerm_firewall.this[0].id
  log_analytics_workspace_id     = var.log_analytics_workspace_id
  log_analytics_destination_type = "Dedicated"
  enabled_log {
    category_group = "allLogs"
  }
}

# Palo Alto Cloud NGFW in the hub, managed from Panorama: the group's choice where it wants one firewall vendor everywhere.
data "azurerm_key_vault_secret" "panorama" {
  count        = local.azure_fw ? 0 : 1
  name         = element(split("/", var.firewall.panorama_config_secret_id), length(split("/", var.firewall.panorama_config_secret_id)) - 1)
  key_vault_id = join("/", slice(split("/", var.firewall.panorama_config_secret_id), 0, 9))
}

resource "azurerm_palo_alto_virtual_network_appliance" "this" {
  count          = local.azure_fw ? 0 : 1
  name           = "nva-lz-${var.code}"
  virtual_hub_id = azurerm_virtual_hub.this.id
}

resource "azurerm_public_ip" "ngfw" {
  count               = local.azure_fw ? 0 : 1
  name                = "pip-ngfw-lz-${var.code}"
  resource_group_name = azurerm_resource_group.hub.name
  location            = var.location
  allocation_method   = "Static"
  sku                 = "Standard"
  zones               = ["1", "2", "3"]
  tags                = var.tags
}

resource "azurerm_palo_alto_next_generation_firewall_virtual_hub_panorama" "this" {
  count                  = local.azure_fw ? 0 : 1
  name                   = "ngfw-lz-${var.code}"
  resource_group_name    = azurerm_resource_group.hub.name
  location               = var.location
  panorama_base64_config = data.azurerm_key_vault_secret.panorama[0].value
  tags                   = var.tags
  network_profile {
    virtual_hub_id               = azurerm_virtual_hub.this.id
    network_virtual_appliance_id = azurerm_palo_alto_virtual_network_appliance.this[0].id
    public_ip_address_ids        = [azurerm_public_ip.ngfw[0].id]
  }
}
