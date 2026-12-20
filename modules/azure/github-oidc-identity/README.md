# azure/github-oidc-identity

A user-assigned managed identity that GitHub Actions signs in as through OIDC, with no client secret. Each federated credential trusts one exact subject in one repo, since Entra doesn't allow wildcards. Used for the platform plan and deploy identities and for every team's deploy identity at vending.

<!-- BEGIN_TF_DOCS -->
## Inputs

| Name | Description | Type | Default | Required |
| --- | --- | --- | --- | --- |
| `github_repository` | The only repo trusted, as owner/name. | `string` | n/a | yes |
| `location` | Azure region for the identity. | `string` | n/a | yes |
| `name` | Managed identity name, for example id-lz-deploy. | `string` | n/a | yes |
| `resource_group_name` | Resource group that holds the identity. | `string` | n/a | yes |
| `subjects` | GitHub OIDC subject suffixes after repo:owner/name:, for example pull_request or environment:prod. Entra matches them exactly. | `list(string)` | n/a | yes |
| `role_assignments` | Roles for the identity, keyed by a stable name, each with an optional ABAC condition (version 2.0 by default). | `map(…)` | `{}` | no |
| `tags` | Tags from modules/shared/tags. | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
| --- | --- |
| `client_id` | Client ID the pipeline signs in with (ARM_CLIENT_ID). |
| `id` | Managed identity resource ID. |
| `principal_id` | Object ID for role assignments. |
| `role_assignment_conditions` | ABAC condition by role key, null where none. |
| `roles` | Role name by scope key. |
| `subjects` | Full OIDC subjects trusted. |
<!-- END_TF_DOCS -->
