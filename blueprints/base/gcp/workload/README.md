# base/gcp/workload

Shared workload base: what every workload type builds in the team's project and its repo. Types call it as `module "base"`.

The base overview is in [../../README.md](../../README.md).

<!-- BEGIN_TF_DOCS -->
## Inputs

| Name | Description | Type | Default | Required |
| --- | --- | --- | --- | --- |
| `app` | App code. | `string` | n/a | yes |
| `deploy_service_account` | Email of the team's deploy service account. | `string` | n/a | yes |
| `environment` | sbx, dev, test or prod. | `string` | n/a | yes |
| `environments` | All of the app's environments, for the repo's workflow. | `list(string)` | n/a | yes |
| `labels` | Labels from the project part. | `map(string)` | n/a | yes |
| `owns_repo` | True for the one tenant folder that creates the repo. | `bool` | n/a | yes |
| `project_id` | The team's project, from the project part. | `string` | n/a | yes |
| `region` | Region folder. | `string` | n/a | yes |
| `team_slug` | GitHub team given write access. | `string` | n/a | yes |
| `workload_identity_provider` | Full name of the GitHub workload identity provider. | `string` | n/a | yes |
| `backup_protected` | Instances to enrol in backup: name => instance ID and tier. | `map(object(…))` | `{}` | no |
| `extra_repo_variables` | Actions variables the workload type adds to the repo. | `map(string)` | `{}` | no |
| `regions` | Every region the app runs in, primary first: Sydney, then Melbourne for recovery. | `list(string)` | `["sydney"]` | no |
| `template_values` | Values for templates/team-repo. | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
| --- | --- |
| `backup` | Team backup vault, plans and enrolled resources. |
| `dr` | DR pattern and targets for this workload's tier. |
| `location` | Google Cloud region for the region folder. |
| `patching` | Patch ring day and rollout. |
| `readiness` | Readiness checks for the tier: the alert on failed scheduled backups (primary folder only). |
| `repo` | Team repo and the Actions variables for this environment. |
| `state_backend` | The team's own state bucket. |
<!-- END_TF_DOCS -->
