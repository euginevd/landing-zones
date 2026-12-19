# shared/naming

Names from docs/standards/naming.md for every cloud: account (`team-app-env`), resource prefix (`team-app-env-region`), repo (`team-app`), Entra group prefix (`cld-team-app-env`), and the cloud region for each region folder.

<!-- BEGIN_TF_DOCS -->
## Inputs

| Name | Description | Type | Default | Required |
| --- | --- | --- | --- | --- |
| `app` | App code from the CMDB: exactly four lowercase letters, for example amla. | `string` | n/a | yes |
| `environment` | Environment code: sbx, dev, test or prod. | `string` | n/a | yes |
| `business_unit` | Optional business unit code, up to 8 characters, prefixed to every name. Null for app-env names. | `string` | `null` | no |
| `max_length` | Cloud name length limit for the account or project name, for example 30 for GCP project IDs. | `number` | `64` | no |
| `region` | Region folder name: sydney, melbourne or singapore. Optional for account-level names. | `string` | `null` | no |

## Outputs

| Name | Description |
| --- | --- |
| `account` | Account, subscription or project name: app-env, cut to max_length. |
| `cloud_regions` | Cloud region names for each region folder, per cloud. |
| `group_prefix` | Entra group name prefix: cld-app-env. Append the role. |
| `prefix` | Resource name prefix: app-env-region. Append the resource type. |
| `region_code` | Three-letter region code, or null. |
| `repo` | Team repo name: the app code. |
<!-- END_TF_DOCS -->
