# gcp/github-wif

A Workload Identity Federation pool and GitHub OIDC provider that accepts only the group's GitHub owners, and service accounts that each trust exact subjects (`repo:<owner>/<name>:environment:<env>` or `pull_request`), granted as `roles/iam.workloadIdentityUser` on the exact principal. No service account keys exist.

<!-- BEGIN_TF_DOCS -->
## Inputs

| Name | Description | Type | Default | Required |
| --- | --- | --- | --- | --- |
| `github_owners` | GitHub owners whose tokens the pool accepts. | `list(string)` | n/a | yes |
| `project_id` | Project that holds the pool and service accounts. | `string` | n/a | yes |
| `service_accounts` | Service account ID => description, repository (owner/name) and exact OIDC subjects it trusts, such as environment:gcp-prod. | `map(…)` | n/a | yes |
| `pool_id` | Workload identity pool ID. | `string` | `"github"` | no |

## Outputs

| Name | Description |
| --- | --- |
| `attribute_condition` | The pool provider's condition. |
| `provider_name` | Full provider name for google-github-actions/auth workload_identity_provider. |
| `service_accounts` | Service account ID => email and the subjects it trusts. |
<!-- END_TF_DOCS -->
