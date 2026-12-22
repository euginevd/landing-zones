# base/aws/access

Shared blueprint base, access part: runs in infra-identity and gives the team read-only console access, removed on decommission.

The base overview is in [../../README.md](../../README.md).

<!-- BEGIN_TF_DOCS -->
## Inputs

| Name | Description | Type | Default | Required |
| --- | --- | --- | --- | --- |
| `account_id` | The vended account (from the account part). | `string` | n/a | yes |
| `readonly_group` | Entra group given read-only access (from the account part). | `string` | n/a | yes |
| `decommission` | True removes the team's access (step 2 of decommissioning). | `bool` | `false` | no |
| `home_region` | Home region. | `string` | `"ap-southeast-2"` | no |
| `state_bucket` | Platform state bucket. | `string` | `"reef-lz-tfstate-syd"` | no |

## Outputs

| Name | Description |
| --- | --- |
| `groups` | Groups with access to the account. |
<!-- END_TF_DOCS -->
