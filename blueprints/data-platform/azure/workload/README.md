# data-platform/azure/workload

Data platform blueprint, workload part: the shared base plus the Azure pieces listed in the blueprint overview.

The blueprint overview is in [../../README.md](../../README.md).

<!-- BEGIN_TF_DOCS -->
## Inputs

| Name | Description | Type | Default | Required |
| --- | --- | --- | --- | --- |
| `app` | App code. | `string` | n/a | yes |
| `deploy_client_id` | Client ID of the team's deploy identity. | `string` | n/a | yes |
| `environment` | sbx, dev, test or prod. | `string` | n/a | yes |
| `environments` | All of the app's environments, for the repo's workflow. | `list(string)` | n/a | yes |
| `owns_repo` | True for the one tenant folder that creates the repo. | `bool` | n/a | yes |
| `region` | Region folder. | `string` | n/a | yes |
| `subscription_id` | The team's subscription, from the subscription part. | `string` | n/a | yes |
| `tags` | Tags from the subscription part. | `map(string)` | n/a | yes |
| `team_slug` | GitHub team given write access. | `string` | n/a | yes |
| `regions` | Every region the app runs in, primary first: Sydney, then Melbourne for recovery. | `list(string)` | `["sydney"]` | no |
| `template_values` | Values for templates/team-repo. | `map(string)` | `{}` | no |
| `zones` | Lake zones, one container each. | `list(string)` | `["raw", "curated"]` | no |

## Outputs

| Name | Description |
| --- | --- |
| `backup` | Backup vault protections and tag policies. |
| `dr` | DR pattern and targets for this workload's tier. |
| `lake` | The data lake: account, zones, and how it is protected. |
| `repo` | Team repo and the Actions variables for this environment. |
| `state_backend` | The team's own state backend. |
<!-- END_TF_DOCS -->
