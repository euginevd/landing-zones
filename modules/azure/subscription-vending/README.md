# azure/subscription-vending

One team subscription from a request file (docs/spec/azure.md section 9), built on Microsoft's `Azure/avm-ptn-alz-sub-vending/azure`:

- Subscription alias in Corp, or Online for an approved internet-facing app.
- A VNet with its range from the AVNM IPAM pool for the environment, connected to the regional hub with routing intent, so internet, on-premises and spoke-to-spoke traffic goes through the hub firewall. Private endpoint traffic inside the VNet and the provider's own traffic don't (docs/spec/network.md section 4).
- A deploy identity per team that trusts only the team repo's GitHub environments, with Contributor and a conditioned RBAC admin role that can grant only listed data roles to service principals.
- Reader for the team's Entra group, and a monthly budget with alerts at 80% and 100% actual and 100% forecast.
- Defender CSPM (`CloudPosture`, Standard, with its five extensions), set here because the ALZ policy that would set it needs Owner.
- Defender for Cloud security contact: the team's security and operations mailboxes plus the SOC, for Medium alerts and up and Critical attack paths.

Decommissioning runs in steps from one field, `decommission = "YYYY-MM-DD"`: the subscription moves to Decommissioned, its VNet leaves the hub, and every role assignment but the platform's goes (steps 1 and 2). Logs stay where they are (step 3). After `hold_days` (30) the next pipeline run cancels it and deletes its VNet, which hands the block back to the IPAM pool (step 4); Azure deletes the subscription about 90 days later. ServiceNow and the request archive are step 5, in the pipeline.

<!-- BEGIN_TF_DOCS -->
## Inputs

| Name | Description | Type | Default | Required |
| --- | --- | --- | --- | --- |
| `billing_scope` | Billing scope (enrollment or MCA invoice section) for new subscriptions. | `string` | n/a | yes |
| `budget` | Monthly budget in the billing currency, with alert contacts. | `object(…)` | n/a | yes |
| `contacts` | Team mailboxes for Defender for Cloud security and operations notices, and a phone number. Billing notices go through the budget. | `object(…)` | n/a | yes |
| `github` | Team repo (owner/name) and the GitHub environments its deploy identity trusts. | `object(…)` | n/a | yes |
| `location` | Primary region. | `string` | n/a | yes |
| `management_groups` | Management group IDs (names): corp, online and decommissioned. | `object(…)` | n/a | yes |
| `name` | Subscription name from modules/shared/naming: app-env. | `string` | n/a | yes |
| `network` | Team VNet: IPAM pool for the environment, prefix length, the regional hub, and DNS servers. | `object(…)` | n/a | yes |
| `tags` | Tags from modules/shared/tags, plus backup-tier. | `map(string)` | n/a | yes |
| `team_group_object_id` | Entra group of the team's people, given Reader only. | `string` | n/a | yes |
| `workload` | Production or DevTest offer. | `string` | n/a | yes |
| `assignable_roles` | Role definition GUIDs the team's deploy identity may grant to its own workload identities. | `list(string)` | see `variables.tf` | no |
| `decommission` | Decommission request date (YYYY-MM-DD), or null while the subscription is active. | `string` | `null` | no |
| `hold_days` | Days in Decommissioned before the subscription is cancelled. | `number` | `30` | no |
| `internet_facing` | Approved internet-facing app: Online instead of Corp. | `bool` | `false` | no |
| `soc_contact` | SOC mailbox; must match security_contact in platform/azure/40-security. | `string` | `"soc@bank.example.com"` | no |

## Outputs

| Name | Description |
| --- | --- |
| `deploy_identity` | Team deploy identity: client ID for AZURE_CLIENT_ID, and its trusted subjects. |
| `lifecycle` | Decommission state: hub connection, people's access, cancel date, whether cancel runs now and whether the VNet stays. |
| `management_group` | Where the subscription sits: Corp, Online or Decommissioned. |
| `rbac_condition` | Condition on the deploy identity's RBAC admin role. |
| `subscription_id` | Subscription ID. |
| `vnet_id` | Team VNet ID. |
<!-- END_TF_DOCS -->
