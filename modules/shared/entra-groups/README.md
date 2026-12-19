# shared/entra-groups

Creates a team's Entra security groups (`cld-team-app-env-role`) at vending, empty and ready for SailPoint to add members. Terraform never manages membership.

<!-- BEGIN_TF_DOCS -->
## Inputs

| Name | Description | Type | Default | Required |
| --- | --- | --- | --- | --- |
| `group_prefix` | Group name prefix, cld-app-env (from shared/naming). | `string` | n/a | yes |
| `description` | What the groups are for, for example the ServiceNow request number. | `string` | `"Created by landing-zones vending"` | no |
| `owners` | Object IDs that own the groups: the pipeline's group-management app. | `list(string)` | `[]` | no |
| `roles` | Roles to create a group for. Team members get readonly; deploy access is the pipeline's alone. | `list(string)` | `["readonly"]` | no |

## Outputs

| Name | Description |
| --- | --- |
| `groups` | Group object ID and name by role. |
<!-- END_TF_DOCS -->
