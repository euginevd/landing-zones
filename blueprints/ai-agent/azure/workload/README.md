# ai-agent/azure/workload

AI agent blueprint, workload part: runs in the team's subscription (state, backup) and GitHub (repo).

The blueprint overview is in [../README.md](../README.md).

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
| `agents` | Runtime identity the agents run as, from the subscription part's agents output. Null for apps without agents. | `object(…)` | `null` | no |
| `log_analytics_workspace_id` | Platform operations workspace, for agent and model logs. | `string` | `"/subscriptions/00000000-0000-0000-0000-000000000101/resourceGroups/rg-lz-management-syd/providers/Microsoft.OperationalInsights/workspaces/law-lz-ops-syd"` | no |
| `regions` | Every region the app runs in, primary first: Sydney, then Melbourne for recovery. | `list(string)` | `["sydney"]` | no |
| `template_values` | Values for templates/team-repo. | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
| --- | --- |
| `agents` | Foundry project, its private stores and the gateway it uses for models. |
| `backup` | Backup vault protections and tag policies. |
| `dr` | DR pattern and targets for this workload's tier. |
| `repo` | Team repo and the Actions variables for this environment. |
| `state_backend` | The team's own state backend. |
<!-- END_TF_DOCS -->
