# aws/github-oidc-roles

A read-only plan role and a deploy role, trusted only by one GitHub repo through OIDC. Pull requests can plan; only `main` and the `dev` and `prod` environments can deploy. Used by bootstrap and by vending for each team account.

<!-- BEGIN_TF_DOCS -->
## Inputs

| Name | Description | Type | Default | Required |
| --- | --- | --- | --- | --- |
| `github_repository` | The only repo trusted, as owner/name. | `string` | n/a | yes |
| `name_prefix` | Prefix for the role names, for example lz or amla-prod. | `string` | n/a | yes |
| `create_oidc_provider` | Create the GitHub OIDC provider in this account. False if it already exists. | `bool` | `true` | no |
| `deploy_policy_arns` | Managed policies attached to the deploy role. | `list(string)` | see `variables.tf` | no |
| `deploy_subjects` | OIDC subjects allowed to assume the deploy role. Defaults to the main branch and the prod and dev environments. | `list(string)` | `null` | no |
| `max_session_duration` | Maximum session length for both roles, in seconds. | `number` | `3600` | no |
| `oidc_provider_arn` | Existing GitHub OIDC provider ARN, when create_oidc_provider is false. | `string` | `null` | no |
| `plan_policy_arns` | Managed policies attached to the read-only plan role. | `list(string)` | see `variables.tf` | no |
| `deploy_role_tags` | Tags on the deploy role. lz-role-prefix sets the only role names it may create (lz-scp-pipeline-only, GR-05). | `map(string)` | `{}` | no |
| `state_bucket_arn` | State bucket the plan role may read and lock. Null to skip. | `string` | `null` | no |

## Outputs

| Name | Description |
| --- | --- |
| `deploy_role_arn` | Deploy role ARN. |
| `deploy_role_name` | Deploy role name. |
| `oidc_provider_arn` | GitHub OIDC provider ARN. |
| `plan_role_arn` | Read-only plan role ARN. |
| `plan_role_name` | Read-only plan role name. |
<!-- END_TF_DOCS -->
