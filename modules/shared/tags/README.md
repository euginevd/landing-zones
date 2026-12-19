# shared/tags

Builds the eight required tags from docs/standards/tagging.md, with validation on every value. Use the `tags` output as AWS `default_tags`, Azure `tags` or GCP `labels`.

<!-- BEGIN_TF_DOCS -->
## Inputs

| Name | Description | Type | Default | Required |
| --- | --- | --- | --- | --- |
| `app` | ServiceNow application ID, for example aml-agents. | `string` | n/a | yes |
| `cost_centre` | Cost centre, cc- and four digits. | `string` | n/a | yes |
| `criticality` | Criticality: critical, important or standard. | `string` | n/a | yes |
| `data_class` | Data classification: public, internal, confidential or restricted. | `string` | n/a | yes |
| `environment` | Environment code: sbx, dev, test or prod. | `string` | n/a | yes |
| `owner` | Owning app code, up to 16 characters. | `string` | n/a | yes |
| `commit` | Git commit SHA the resources are deployed from. Stamped by the pipeline; 'local' outside it. | `string` | `"local"` | no |
| `expiry` | Optional expiry date (YYYY-MM-DD) for temporary resources. Phase two. | `string` | `null` | no |
| `repo` | Repo the resources are deployed from. Stamped by the pipeline. | `string` | `"landing-zones"` | no |

## Outputs

| Name | Description |
| --- | --- |
| `keys` | The eight required tag keys. |
| `tags` | The required tags as a map, usable as AWS tags, Azure tags or GCP labels. |
<!-- END_TF_DOCS -->
