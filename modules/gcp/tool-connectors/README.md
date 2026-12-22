# gcp/tool-connectors

Tool connectors (docs/spec/tooling.md): each vendor's service account, with narrow roles at the organisation. No keys here.

<!-- BEGIN_TF_DOCS -->
## Inputs

| Name | Description | Type | Default | Required |
| --- | --- | --- | --- | --- |
| `connectors` | Tool => gcp block from policies/tooling/connectors.yaml (vendor member and roles). | `map(…)` | n/a | yes |
| `org_id` | Organisation the roles are granted at. | `string` | n/a | yes |
| `agent_folders` | Folders whose servers get the agents. | `list(string)` | `[]` | no |
| `artifactory` | Artifactory mirror URLs for agent packages. | `object(…)` | see `variables.tf` | no |
| `server_agents` | Agent => Linux and Windows package names, from the group's Artifactory mirror. | `map(…)` | `{}` | no |

## Outputs

| Name | Description |
| --- | --- |
| `agents` | Agents installed on every server. |
| `grants` | Tool => roles at the organisation. |
<!-- END_TF_DOCS -->
