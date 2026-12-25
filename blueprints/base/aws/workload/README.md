# base/aws/workload

Shared workload base: what every workload type builds in the team's account and its repo. Types call it as `module "base"`.

The base overview is in [../../README.md](../../README.md).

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
| `boundary_actions` | Services the workload type's app roles may use in this account; logs, KMS and VPC networking are always in. | `list(string)` | `[]` | no |
| `boundary_statements` | Extra statements the workload type adds to the permissions boundary. | `list(any)` | `[]` | no |
| `decommission` | Date decommissioning starts, or null. | `string` | `null` | no |
| `extra_repo_variables` | Actions variables the workload type adds to the repo. | `map(string)` | `{}` | no |
| `first_environment` | Environment the repo's pull request plans run against. | `string` | `"dev"` | no |
| `hold_days` | Days before a decommissioned account closes; the VPC goes then too. | `number` | `30` | no |
| `home_region` | Home region. | `string` | `"ap-southeast-2"` | no |
| `network` | From the request's network block: a private VPC, its internet access (none, or approved for the destinations the request names) and on-premises routes. | `object(…)` | `{}` | no |
| `owns_repo` | True in the one folder that creates the team repo. | `bool` | `false` | no |
| `platform_role_names` | Platform roles the type adds, besides deploy and plan, that app roles and the deploy role must leave alone. | `list(string)` | `[]` | no |
| `prod_reviewer_team_ids` | GitHub teams that approve prod deployments. | `list(number)` | `[]` | no |
| `state_bucket` | Platform state bucket. | `string` | `"reef-lz-tfstate-syd"` | no |
| `template_values` | Values for the repo's README template. | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
| --- | --- |
| `account_id` | The team's account. |
| `aws_region` | AWS region name for the region folder. |
| `backup_vault` | Local backup vault in this region. |
| `deploy_role_arn` | Deploy role the team's repo assumes (account-level folders only). |
| `dr` | DR pattern and targets for this workload's tier. |
| `has_vpc` | Whether the VPC is there: asked for, and not yet removed by decommissioning. Known at plan time. |
| `kms_key_arn` | The account's KMS key in this region. |
| `log_bucket` | Log Archive bucket for this region. |
| `permissions_boundary_arn` | The boundary every team-made role must carry (account-level folders only). |
| `readiness` | Readiness checks for the tier: Resilience Hub registration (primary folder) and recovery point rules. |
| `repo` | Team repo, GitHub environment and the variables the pipeline reads (account-level folders only). |
| `repo_files` | Starter files written to the team repo (owning folder only). |
| `subnet_ids` | Private subnet IDs, one per availability zone. |
| `vpc_cidr` | Range IPAM gave the VPC, or null without one. |
| `vpc_id` | The team's private VPC in this region, or null if the request didn't ask for one. |
<!-- END_TF_DOCS -->
