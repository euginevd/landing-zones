# base/azure/workload

Shared workload base: what every workload type builds in the team's subscription and its repo. Types call it as `module "base"`.

The base overview is in [../../README.md](../../README.md).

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
| `extra_repo_variables` | Actions variables the workload type adds to the repo. | `map(string)` | `{}` | no |
| `private_endpoints` | Services to reach privately: name => resource ID, subresource and private DNS zones. Empty for none. | `map(object(…))` | `{}` | no |
| `private_network` | True when the type uses the team VNet: reads it and adds the snet-pe subnet. | `bool` | `false` | no |
| `regions` | Every region the app runs in, primary first: Sydney, then Melbourne for recovery. | `list(string)` | `["sydney"]` | no |
| `template_values` | Values for templates/team-repo. | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
| --- | --- |
| `backup` | Backup vault protections and tag policies. |
| `dr` | DR pattern and targets for this workload's tier. |
| `location` | Azure region name for the region folder. |
| `private_endpoints` | Private endpoint names, by service. |
| `readiness` | Readiness checks for the tier: service group with its zonal goal, and the zone resilience audit (primary folder only). |
| `repo` | Team repo and the Actions variables for this environment. |
| `resource_group` | The workload's platform resource group. |
| `state_backend` | The team's own state backend. |
| `team_network` | The team VNet, its resource group and address space, when the type uses private endpoints. |
<!-- END_TF_DOCS -->
