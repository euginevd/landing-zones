# aws/state-backend

S3 bucket for Terraform state with native S3 locking (`use_lockfile = true`), versioning, a customer-managed KMS key, Block Public Access and TLS 1.2+ only. Used by `platform/aws/00-bootstrap`.

<!-- BEGIN_TF_DOCS -->
## Inputs

| Name | Description | Type | Default | Required |
| --- | --- | --- | --- | --- |
| `bucket_name` | Name of the S3 bucket that holds Terraform state. | `string` | n/a | yes |
| `state_reader_role_arns` | Roles that may read and lock state (the plan and deploy roles). | `list(string)` | n/a | yes |
| `noncurrent_version_days` | Days to keep old versions of state files. | `number` | `365` | no |

## Outputs

| Name | Description |
| --- | --- |
| `backend_config` | Values for each folder's backend.hcl (the key is set per folder). |
| `bucket` | State bucket name. |
| `kms_key_arn` | KMS key encrypting state. |
<!-- END_TF_DOCS -->
