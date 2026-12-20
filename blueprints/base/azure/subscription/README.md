# base/azure/subscription

Shared blueprint base, subscription part: Entra groups, the vended subscription and, for apps with agents, their Entra Agent IDs (docs/spec/azure.md section 9).

The base overview is in [../../README.md](../../README.md).

<!-- BEGIN_TF_DOCS -->
## Inputs

| Name | Description | Type | Default | Required |
| --- | --- | --- | --- | --- |
| `app` | App code. | `string` | n/a | yes |
| `budget_emails` | Budget alert contacts. | `list(string)` | n/a | yes |
| `contacts` | Provider notice contacts from the request: security, billing and operations mailboxes, and a phone number. | `object(…)` | n/a | yes |
| `cost_centre` | Cost centre, cc- and four digits. | `string` | n/a | yes |
| `criticality` | critical, important or standard; sets the backup tier. | `string` | n/a | yes |
| `data_class` | Data classification. | `string` | n/a | yes |
| `environment` | sbx, dev, test or prod. | `string` | n/a | yes |
| `monthly_budget` | Monthly budget in the billing currency. | `number` | n/a | yes |
| `region` | Primary region folder: sydney, melbourne or singapore. | `string` | n/a | yes |
| `ticket` | ServiceNow request number. | `string` | n/a | yes |
| `agents` | Agents in the app; each gets its own Entra Agent ID. Empty for apps without agents. | `list(string)` | `[]` | no |
| `commit` | Git commit SHA, stamped by the pipeline. | `string` | `"local"` | no |
| `decommission` | Decommission request date, or null. | `string` | `null` | no |
| `github_owner` | GitHub organisation for team repos. | `string` | `"bank"` | no |
| `internet_facing` | Approved internet-facing app (Online management group). | `bool` | `false` | no |
| `owner` | Owning team's group ID from the CMDB, for the owner tag. Null means <app>-owners. | `string` | `null` | no |
| `vnet_prefix_length` | Team VNet size from the IPAM pool. | `number` | `22` | no |

## Outputs

| Name | Description |
| --- | --- |
| `agents` | Runtime identity the agents run as (the gateway caller), and each agent's Entra Agent ID. |
| `deploy_identity` | Deploy identity client ID and trusted subjects. |
| `lifecycle` | Decommission state. |
| `management_group` | Corp, Online or Decommissioned. |
| `readonly_group` | The team's Entra read-only group. |
| `subscription_id` | The team's subscription. |
| `vnet_id` | Team VNet, connected to the regional hub. |
<!-- END_TF_DOCS -->
