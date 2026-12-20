# base/gcp/project

Shared blueprint base, project part: Entra group and the vended project (docs/spec/gcp.md section 9).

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
| `commit` | Git commit SHA, stamped by the pipeline. | `string` | `"local"` | no |
| `decommission` | Decommission request date, or null. | `string` | `null` | no |
| `extra_apis` | Further APIs the team asked for; each must be on the GR-11 approved list. | `list(string)` | `[]` | no |
| `github_owner` | GitHub organisation for team repos. | `string` | `"bank"` | no |
| `owner` | Owning team's group ID from the CMDB, for the owner tag. Null means <app>-owners. | `string` | `null` | no |
| `subnet_prefix_length` | Team subnet size from the environment range. | `number` | `22` | no |

## Outputs

| Name | Description |
| --- | --- |
| `deploy_identity` | Deploy service account and the subject it trusts. |
| `folder` | Environment folder, or Decommissioned. |
| `lifecycle` | Decommission state. |
| `perimeter` | VPC Service Controls perimeter the project is in, if any. |
| `project_id` | The team's project. |
| `readonly_group` | The team's Entra read-only group. |
| `subnet` | Team subnet in the Shared VPC. |
| `workload_identity_provider` | For the team repo's GCP_WORKLOAD_IDENTITY_PROVIDER. |
<!-- END_TF_DOCS -->
