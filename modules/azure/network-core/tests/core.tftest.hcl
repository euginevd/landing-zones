mock_provider "azurerm" {
  source = "../../../tests/modules/mocks/azurerm"
}

run "ip_plan" {
  module {
    source = "../../shared/ip-plan"
  }
}

run "core" {
  command = apply
  variables {
    location                = "australiaeast"
    resource_group_name     = "rg-lz-connectivity-syd"
    dns_resource_group_name = "rg-lz-dns-syd"
    ddos_plan_name          = "ddos-lz-syd"
    ip_plan                 = run.ip_plan.plan.azure
    azure_block             = run.ip_plan.cloud_blocks.azure
    regions                 = { sydney = "australiaeast", melbourne = "australiasoutheast", singapore = "southeastasia" }
    landing_zones_mg_id     = "/providers/Microsoft.Management/managementGroups/bank"
  }

  assert {
    condition     = output.ipam_ranges.azure == "10.96.0.0/11" && output.ipam_ranges["sydney-prod"] == "10.96.0.0/15"
    error_message = "IPAM pools must follow the IP plan."
  }
  assert {
    condition     = length(output.ipam_pools) == 1 + 3 + 12
    error_message = "One pool for Azure, one per region and one per region-environment."
  }
  assert {
    condition     = contains(keys(output.private_dns_zone_ids), "privatelink.blob.core.windows.net") && contains(keys(output.private_dns_zone_ids), "azure.bank.internal")
    error_message = "Central Private Link zones and the internal zone must exist."
  }
  assert {
    condition     = output.admin_rules["deny-internet-high-risk"].action == "Deny" && contains(output.admin_rules["deny-internet-high-risk"].ports, "3389")
    error_message = "RDP and other high-risk ports must be denied from the internet by admin rule."
  }
  assert {
    condition     = output.admin_rules["deny-nonprod-to-prod-sydney"].action == "Deny"
    error_message = "Nonprod must never reach prod directly."
  }
}
