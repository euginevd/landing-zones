# shared/tags

Builds the seven required tags from docs/standards/tagging.md, plus `repo` and `commit`, with validation on every value. Use the `tags` output as AWS `default_tags`, Azure `tags` or GCP `labels`.

<!-- BEGIN_TF_DOCS -->
## Inputs

| Name | Description | Type | Default | Required |
| --- | --- | --- | --- | --- |
| `app` | App code from the CMDB: exactly four lowercase letters, for example amla. | `string` | n/a | yes |
| `cost_centre` | Cost centre, cc- and four digits. | `string` | n/a | yes |
| `criticality` | Criticality: critical, important or standard. | `string` | n/a | yes |
| `data_class` | Data classification: public, internal, confidential or restricted. | `string` | n/a | yes |
| `environment` | Environment code: sbx, dev, test or prod. | `string` | n/a | yes |
| `owner` | Owner: the app code for team resources, or a platform team name, up to 16 characters. | `string` | n/a | yes |
| `company` | Company in the group that owns the resource, from the request. The platform's own resources use group. | `string` | `"group"` | no |
| `commit` | Git commit SHA the resources are deployed from. Stamped by the pipeline; 'local' outside it. | `string` | `"local"` | no |
| `expiry` | Optional expiry date (YYYY-MM-DD) for temporary resources. Plans fail once it has passed. | `string` | `null` | no |
| `repo` | Repo the resources are deployed from. Stamped by the pipeline. | `string` | `"landing-zones"` | no |

## Outputs

| Name | Description |
| --- | --- |
| `keys` | The seven required tag keys. |
| `tags` | The required tags as a map, usable as AWS tags, Azure tags or GCP labels. |
<!-- END_TF_DOCS -->
