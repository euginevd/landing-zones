# aws/team-access

Runs in infra-identity (Identity Center delegated admin). Assigns the team's Entra groups, synced through SCIM, to their account with the read-only permission set. Deploy access stays with the pipeline.

<!-- BEGIN_TF_DOCS -->
## Inputs

| Name | Description | Type | Default | Required |
| --- | --- | --- | --- | --- |
| `account_id` | The team's account. | `string` | n/a | yes |
| `assignments` | Entra group display name (synced through SCIM) => permission set ARN. Teams get read-only. | `map(string)` | n/a | yes |
| `identity_store_id` | Identity store ID (20-identity). | `string` | n/a | yes |
| `instance_arn` | IAM Identity Center instance ARN (20-identity). | `string` | n/a | yes |

## Outputs

| Name | Description |
| --- | --- |
| `groups` | Groups given access to the account. |
<!-- END_TF_DOCS -->
