# base/aws/account

Shared blueprint base, account part: Entra group, the account in the right OU, budget and SCPs. Every workload type uses it.

The base overview is in [../../README.md](../../README.md).

<!-- BEGIN_TF_DOCS -->
## Inputs

| Name | Description | Type | Default | Required |
| --- | --- | --- | --- | --- |
| `app` | App code. | `string` | n/a | yes |
| `budget_emails` | Budget alert recipients. | `list(string)` | n/a | yes |
| `contacts` | Provider notice contacts from the request: security, billing and operations mailboxes, and a phone number. | `object(…)` | n/a | yes |
| `cost_centre` | Cost centre. | `string` | n/a | yes |
| `criticality` | critical, important or standard. | `string` | n/a | yes |
| `customer_data` | Holds Australian customer data: attaches GR-08, as the confidential and restricted classes do. | `bool` | n/a | yes |
| `data_class` | Data classification. | `string` | n/a | yes |
| `environment` | Environment code: sbx, dev, test or prod. | `string` | n/a | yes |
| `monthly_budget_usd` | Monthly budget for this environment. | `number` | n/a | yes |
| `ticket` | ServiceNow request number. | `string` | n/a | yes |
| `commit` | Git commit SHA, set by the pipeline. | `string` | `"local"` | no |
| `decommission` | Date decommissioning starts, or null: Suspended OU, then closed after the hold. | `string` | `null` | no |
| `home_region` | Home region. | `string` | `"ap-southeast-2"` | no |
| `owner` | Owning team's group ID from the CMDB, for the owner tag. Null means <app>-owners. | `string` | `null` | no |
| `state_bucket` | Platform state bucket. | `string` | `"reef-lz-tfstate-syd"` | no |

## Outputs

| Name | Description |
| --- | --- |
| `account_id` | The vended account. |
| `account_name` | Account name. |
| `execution_role_arn` | Role used to baseline the new account. |
| `parent_id` | OU the account sits in; a registered OU means Control Tower enrols it. |
| `readonly_group` | Entra group with read-only console access. |
| `tags` | Mandatory tags for the account's resources. |
<!-- END_TF_DOCS -->
