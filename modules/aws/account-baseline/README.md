# aws/account-baseline

Runs inside a newly vended account, through `AWSControlTowerExecution`: a state bucket for the team repo, GitHub OIDC provider and the plan and deploy roles (trusting only the team's repo and environment), a workload KMS key (multi-Region when the account spans regions, and usable by the account's log groups and Aurora DSQL clusters), API Gateway's logging role, EBS encryption by default and S3 Block Public Access for the account.

<!-- BEGIN_TF_DOCS -->
## Inputs

| Name | Description | Type | Default | Required |
| --- | --- | --- | --- | --- |
| `environment` | Environment code (sbx, dev, test, prod); the deploy role trusts only this GitHub environment. | `string` | n/a | yes |
| `github_repository` | The team's repo, owner/name: the only repo the deploy role trusts. | `string` | n/a | yes |
| `name` | Account name, app-env. | `string` | n/a | yes |
| `regions` | Regions the account uses: the KMS key is multi-Region with a replica in each extra one. | `list(string)` | n/a | yes |
| `deploy_policy_arns` | Managed policies for the deploy role; the blueprint narrows this per workload. | `list(string)` | see `variables.tf` | no |
| `retired` | True strips the pipeline roles of their policies, so the team's repo can no longer change the account. | `bool` | `false` | no |

## Outputs

| Name | Description |
| --- | --- |
| `deploy_role_arn` | Deploy role, trusted only by the team's repo and environment. |
| `kms_key_arn` | Workload KMS key in the primary region. |
| `plan_role_arn` | Read-only plan role for pull requests. |
| `state_bucket` | The team's own Terraform state bucket. |
<!-- END_TF_DOCS -->
