# gcp/state-bucket

A Cloud Storage bucket for Terraform state: object versioning, 90-day soft delete, uniform bucket-level access, public access prevention enforced, and an HSM-protected Cloud KMS key rotated every 90 days. The gcs backend locks state with a lock object, so no extra lock table is needed.

<!-- BEGIN_TF_DOCS -->
## Inputs

| Name | Description | Type | Default | Required |
| --- | --- | --- | --- | --- |
| `labels` | Labels. | `map(string)` | n/a | yes |
| `location` | Region. | `string` | n/a | yes |
| `name` | Bucket name, also used for the key ring and key. | `string` | n/a | yes |
| `project_id` | Project that holds the bucket. | `string` | n/a | yes |

## Outputs

| Name | Description |
| --- | --- |
| `bucket` | State bucket name. |
| `kms_key_id` | The bucket's customer-managed key. |
| `protection` | Settings the tests check. |
<!-- END_TF_DOCS -->
