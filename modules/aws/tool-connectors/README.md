# aws/tool-connectors

Tool connectors in every account (docs/spec/tooling.md): one role per tool, trusted only by its vendor with an external ID. No keys.

<!-- BEGIN_TF_DOCS -->
## Inputs

| Name | Description | Type | Default | Required |
| --- | --- | --- | --- | --- |
| `connectors` | Tool => aws block from policies/tooling/connectors.yaml (principal, external_id, managed_policies). | `map(…)` | n/a | yes |
| `home_region` | Region the IAM roles deploy from (IAM is global). | `string` | n/a | yes |
| `regions` | Regions where agents are installed. | `list(string)` | n/a | yes |
| `target_ou_ids` | OUs whose accounts get the connector roles and agents (the root for all). | `list(string)` | n/a | yes |
| `server_agents` | Agent => Distributor package name, installed on every managed instance. | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
| --- | --- |
| `agents` | Agent => package, and the regions it's installed in. |
| `roles` | Tool => role name in every account, and the vendor it trusts. |
| `template` | Connector StackSet template, for the tests. |
<!-- END_TF_DOCS -->
