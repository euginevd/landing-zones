# ai-agent/aws/workload

AI agent blueprint, workload part: runs in the team's account; baselines it, adds its backup vault and wires up the repo.

On decommission (`decommission` is the start date) the pipeline roles lose their policies and the VPC leaves Cloud WAN. After `hold_days` the VPC is deleted, which returns its range to the IPAM pool, in the same run that closes the account. Apply the recovery-region folder before the primary one, since the primary run closes the account.

The blueprint overview is in [../README.md](../README.md).

Critical and important workloads are registered with Resilience Hub (`dr.tf`): a policy with the tier's RTO, RPO and backup interval, and a service that finds the workload's resources by its `app-code` tag, so readiness drift shows between DR tests.

<!-- BEGIN_TF_DOCS -->
## Inputs

| Name | Description | Type | Default | Required |
| --- | --- | --- | --- | --- |
| `account_level` | True in the primary region folder: it baselines the account and wires up the repo. | `bool` | n/a | yes |
| `account_name` | Account name, app-env. | `string` | n/a | yes |
| `backup_tier` | Backup tier for the team's resources. | `string` | n/a | yes |
| `environment` | Environment code. | `string` | n/a | yes |
| `environments` | All the team's environments, in deploy order. | `list(string)` | n/a | yes |
| `github_owner` | GitHub organisation that holds team repos. | `string` | n/a | yes |
| `region` | Region folder this tenant folder is for: sydney, melbourne or singapore. | `string` | n/a | yes |
| `regions` | All region folders for this environment, primary first. | `list(string)` | n/a | yes |
| `repo` | Team repo name: the app code. | `string` | n/a | yes |
| `tags` | Mandatory tags (from the account part), plus backup. | `map(string)` | n/a | yes |
| `team_slug` | GitHub team for the app's engineers. | `string` | n/a | yes |
| `decommission` | Date decommissioning starts, or null. | `string` | `null` | no |
| `first_environment` | Environment the repo's pull request plans run against. | `string` | `"dev"` | no |
| `gateway_policy_mode` | How the gateway's policy engine acts on a denied tool call: LOG_ONLY records it, ENFORCE refuses it. Null means ENFORCE in prod and LOG_ONLY elsewhere. | `string` | `null` | no |
| `hold_days` | Days before a decommissioned account closes; the VPC goes then too. | `number` | `30` | no |
| `home_region` | Home region. | `string` | `"ap-southeast-2"` | no |
| `model_profile` | Approved cross-region (Australia) inference profile the app's own profile copies from. | `string` | `"au.anthropic.claude-sonnet-5-5"` | no |
| `network` | From the request's network block: a private VPC, its internet access (none for now) and on-premises routes. | `object(…)` | `{}` | no |
| `owns_repo` | True in the one folder that creates the team repo. | `bool` | `false` | no |
| `prod_reviewer_team_ids` | GitHub teams that approve prod deployments. | `list(number)` | `[]` | no |
| `state_bucket` | Platform state bucket. | `string` | `"bank-lz-tfstate-syd"` | no |
| `template_values` | Values for the repo's README template. | `map(string)` | `{}` | no |
| `trace_index_percent` | Share of spans Transaction Search indexes as trace summaries. 1% is free; all spans are kept regardless. | `number` | `1` | no |

## Outputs

| Name | Description |
| --- | --- |
| `backup_vault` | Local backup vault in this region. |
| `deploy_role_arn` | Deploy role the team's repo assumes (account-level folders only). |
| `dr` | DR pattern and targets for this workload's tier. |
| `inference_profile_arn` | The app's application inference profile in this region. |
| `permissions_boundary_arn` | The boundary every team-made role must carry (account-level folders only). |
| `policy_engine_arn` | The tools gateway's policy engine in this region; the team repo writes its Cedar policies into it. |
| `repo` | Team repo, GitHub environment and the variables the pipeline reads (account-level folders only). |
| `repo_files` | Starter files written to the team repo (owning folder only). |
| `subnet_ids` | Private subnet IDs, one per availability zone. |
| `vpc_id` | The team's private VPC in this region, or null if the request didn't ask for one. |
<!-- END_TF_DOCS -->
