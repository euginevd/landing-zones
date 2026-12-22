# azure/network-core

The global half of the Azure network (docs/spec/azure.md section 6), applied once from `platform/azure/50-network/sydney`:

- One Standard Virtual WAN; each region's secured hub comes from `azure/network-hub`.
- The DDoS Network Protection plan and the central Private Link DNS zones, named as the ALZ policy defaults expect, plus `azure.reef.internal`.
- Azure Virtual Network Manager scoped to the group root: IPAM pools for Azure's /11, each region's /13 and each environment's /15, a network group every landing zone VNet joins by policy, and security admin rules that deny high-risk ports from the internet and nonprod-to-prod traffic, which team NSGs can't override.

<!-- BEGIN_TF_DOCS -->
## Inputs

| Name | Description | Type | Default | Required |
| --- | --- | --- | --- | --- |
| `azure_block` | Azure's /11. | `string` | n/a | yes |
| `ddos_plan_name` | DDoS Network Protection plan name, the one the ALZ policy defaults point at. | `string` | n/a | yes |
| `dns_resource_group_name` | Resource group for the private DNS zones, the name the ALZ DNS policy expects. | `string` | n/a | yes |
| `ip_plan` | Azure part of the IP plan: region => { block, environments = { env => cidr } }. | `map(…)` | n/a | yes |
| `landing_zones_mg_id` | Management group AVNM manages: the group intermediate root. | `string` | n/a | yes |
| `location` | Home region for global resources. | `string` | n/a | yes |
| `regions` | Region folder => Azure location. | `map(string)` | n/a | yes |
| `resource_group_name` | Connectivity resource group (created here). | `string` | n/a | yes |
| `blocked_ports` | Inbound ports AVNM security admin rules deny from the internet; team NSGs can't override them. | `list(string)` | see `variables.tf` | no |
| `internal_zone` | Azure's internal DNS zone. | `string` | `"azure.reef.internal"` | no |
| `private_link_zones` | Private Link DNS zones held centrally in infra-connectivity. | `list(string)` | see `variables.tf` | no |
| `tags` | Tags from modules/shared/tags. | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
| --- | --- |
| `admin_rules` | Security admin rules: name => action and ports. |
| `ddos_plan_id` | DDoS Network Protection plan ID. |
| `ipam_pools` | IPAM pool IDs: azure, per region and per region-environment. |
| `ipam_ranges` | IPAM pool ranges by pool key, for the tests and vending. |
| `network_manager_id` | AVNM ID. |
| `private_dns_zone_ids` | Private Link and internal zone IDs by name. |
| `security_admin_configuration_id` | Security admin configuration, deployed per region by the hubs. |
| `virtual_wan_id` | Virtual WAN ID. |
<!-- END_TF_DOCS -->
