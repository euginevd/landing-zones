# azure/tool-connectors

Tool connectors (docs/spec/tooling.md): each vendor's multi-tenant app, consented once, with narrow roles at the group's root management group.

<!-- BEGIN_TF_DOCS -->
## Inputs

| Name | Description | Type | Default | Required |
| --- | --- | --- | --- | --- |
| `connectors` | Tool => azure block from policies/tooling/connectors.yaml (vendor app ID and roles). | `map(…)` | n/a | yes |
| `scope` | Management group the roles are granted at (the group's root, so every subscription is covered). | `string` | n/a | yes |

## Outputs

| Name | Description |
| --- | --- |
| `grants` | Tool => roles at the scope. |
<!-- END_TF_DOCS -->
