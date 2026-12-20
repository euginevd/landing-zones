# web-app/azure/workload

Web app blueprint, workload part: the shared base plus the Azure pieces listed in the blueprint overview.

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
| `plan_sku` | App Service plan size. Premium v3 for VNet integration and zone redundancy. | `string` | `"P1v3"` | no |
| `regions` | Every region the app runs in, primary first: Sydney, then Melbourne for recovery. | `list(string)` | `["sydney"]` | no |
| `runtime` | App Service Linux runtime stack the team deploys, such as DOTNETCORE|9.0 or NODE|22-lts. | `string` | `"DOTNETCORE|9.0"` | no |
| `template_values` | Values for templates/team-repo. | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
| --- | --- |
| `backup` | Backup vault protections and tag policies. |
| `dr` | DR pattern and targets for this workload's tier. |
| `repo` | Team repo and the Actions variables for this environment. |
| `state_backend` | The team's own state backend. |
| `web` | The web app and how it is reached. |
<!-- END_TF_DOCS -->
