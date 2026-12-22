# azure/platform-config

Constants for the Azure platform: tenant, platform subscriptions, regions, management group IDs (live or `reef-canary`) and the state backend. No resources, so every layer reads the same values without remote state.

```hcl
module "config" {
  source = "../../../modules/azure/platform-config"
}
```

The IDs are fictional. Swap them when adopting the repo (see [docs/guides/production.md](../../../docs/guides/production.md)).

<!-- BEGIN_TF_DOCS -->
## Inputs

| Name | Description | Type | Default | Required |
| --- | --- | --- | --- | --- |
| `canary` | Return the reef-canary copy of the hierarchy instead of the live one. | `bool` | `false` | no |

## Outputs

| Name | Description |
| --- | --- |
| `connectivity` | Connectivity resource group, DNS zone resource group and DDoS plan ID. |
| `ip_plan` | Azure part of the IP plan: region => { block, environments }. |
| `management_groups` | Management group IDs by role, live or canary. |
| `onprem_ranges` | On-premises ranges, for routes and firewall rules. |
| `regions` | Azure location, three-letter code and paired region per region folder. |
| `shared_networks` | Platform VNet ranges per region: hub, dns, identity, ai_platform, edge, management. |
| `state` | Backend settings shared by every Azure layer; append key. |
| `state_key` | State key prefix for platform layers. |
| `subscription_names` | Platform subscription display names by role. |
| `subscriptions` | Platform subscription IDs by role, plus the billing scope used for vending. |
| `tenant_id` | Entra tenant ID. |
<!-- END_TF_DOCS -->
