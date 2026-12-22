# gcp/project-vending

One team project from a request (docs/spec/gcp.md section 9), on Google's project factory module.

- The project in its environment folder, with billing, the eight labels plus `backup-tier`, no default network, the default service account disabled, a lien, Essential Contacts (security and legal to the security mailbox, technical, incidents and suspension to operations, billing to the billing and budget mailboxes), and a budget alerting at 80% and 100%.
- A team subnet allocated from the environment's reserved range in the region, attached through Shared VPC.
- A deploy service account that trusts only the team repo's environment through Workload Identity Federation. It can manage the project but grant only approved roles, and joins `cld-pipelines` so GR-05 lets it write.
- Viewer for the team's Entra group.

Decommissioning, from the `decommission` date: the project moves to Decommissioned, leaves the Shared VPC, people and the deploy SA lose access, and the lien comes off. After `hold_days` the plan deletes the project and its subnet and internal range, which returns the block to the environment range; Google keeps the project recoverable for 30 more days.

<!-- BEGIN_TF_DOCS -->
## Inputs

| Name | Description | Type | Default | Required |
| --- | --- | --- | --- | --- |
| `billing_account` | Billing account ID. | `string` | n/a | yes |
| `budget` | Monthly budget in the billing currency, and who is told. | `object(…)` | n/a | yes |
| `contacts` | Team mailboxes for Google's security, technical and billing notices (Essential Contacts). phone is unused here. | `object(…)` | n/a | yes |
| `folders` | Target environment folder and the Decommissioned folder (folders/<id>). | `object(…)` | n/a | yes |
| `github` | Team repo and the environment its deploy SA trusts; pool is the seed's workload identity pool. | `object(…)` | n/a | yes |
| `labels` | The eight labels plus backup-tier. | `map(string)` | n/a | yes |
| `name` | Project name, <team>-<app>-<env>; the project ID adds the group prefix. | `string` | n/a | yes |
| `org_id` | Organisation ID. | `string` | n/a | yes |
| `prefix` | Project ID prefix. | `string` | n/a | yes |
| `team_group` | Team's Entra read-only group email, provisioned to Cloud Identity by SCIM. | `string` | n/a | yes |
| `apis` | APIs to enable. | `list(string)` | see `variables.tf` | no |
| `approved_services` | GR-11 approved services; null skips the check. | `list(string)` | `null` | no |
| `decommission` | Date (YYYY-MM-DD) decommissioning starts, or null. | `string` | `null` | no |
| `grantable_roles` | Roles the team's deploy SA may grant inside its project. | `list(string)` | see `variables.tf` | no |
| `hold_days` | Days in Decommissioned before the project is deleted. Google then keeps it recoverable for 30 more. | `number` | `30` | no |
| `network` | Shared VPC host, VPC, reserved range for this environment and region, and subnet size. Null for Sandbox. | `object(…)` | `null` | no |
| `pipeline_group` | Group of deploy service accounts exempt from GR-05. | `string` | `"cld-pipelines@reef.example.com"` | no |

## Outputs

| Name | Description |
| --- | --- |
| `deploy_identity` | Deploy service account, the subject it trusts and its roles. |
| `essential_contacts` | Essential Contacts by mailbox and notification category. |
| `folder` | Where the project sits. |
| `grant_condition` | Condition on the deploy SA's IAM admin role. |
| `lifecycle` | Decommission state: Shared VPC attachment, people's access, delete date and whether deletion runs now. |
| `project_id` | Project ID. |
| `project_number` | Project number, or null once deleted. |
| `subnet` | Team subnet in the Shared VPC, if any. |
<!-- END_TF_DOCS -->
