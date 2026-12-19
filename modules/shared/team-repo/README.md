# shared/team-repo

Creates the team's private workload repo from `templates/team-repo/` (only in the tenant folder that owns it), gives the team write access, protects main with a ruleset, and adds a GitHub environment with the Actions variables the pipeline needs (deploy and plan role ARNs, region, state bucket). Only `main` can deploy, and prod needs a reviewer.

<!-- BEGIN_TF_DOCS -->
## Inputs

| Name | Description | Type | Default | Required |
| --- | --- | --- | --- | --- |
| `create` | True for the one tenant folder that owns the repo; the others only add their environment. | `bool` | n/a | yes |
| `environment` | GitHub environment for this tenant folder: sbx, dev, test or prod. | `string` | n/a | yes |
| `name` | Repo name: the app code. | `string` | n/a | yes |
| `team_slug` | GitHub team given write access (synced from the team's Entra group). | `string` | n/a | yes |
| `variables` | Actions variables for this environment, such as AWS_DEPLOY_ROLE_ARN and AWS_REGION. | `map(string)` | n/a | yes |
| `cloud` | Cloud whose infra starter and deploy workflow the repo gets: aws, azure or gcp. | `string` | `"aws"` | no |
| `prod_reviewer_team_ids` | Teams that must approve prod deployments. | `list(number)` | `[]` | no |
| `template_dir` | Path to the starter files. | `string` | `null` | no |
| `template_values` | Values for the .tftpl files in templates/team-repo. | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
| --- | --- |
| `environment` | GitHub environment this folder wired up. |
| `files` | Starter files written to the repo. |
| `repository` | Repo name. |
| `variables` | Actions variable names set on the environment. |
<!-- END_TF_DOCS -->
