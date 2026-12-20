# aws/log-archive-region

One region's slice of the log archive in sec-log-archive: an Object Lock (compliance, seven years) bucket for VPC flow logs, DNS query logs and access logs, encrypted with a regional KMS key, and Amazon Security Lake collecting every account's logs and findings in OCSF, kept one year as the searchable copy.

<!-- BEGIN_TF_DOCS -->
## Inputs

| Name | Description | Type | Default | Required |
| --- | --- | --- | --- | --- |
| `account_id` | The sec-log-archive account ID. | `string` | n/a | yes |
| `meta_store_manager_role_arn` | Security Lake meta store manager role (created once, in the Sydney folder). | `string` | n/a | yes |
| `org_id` | AWS Organizations ID; only the org may deliver logs. | `string` | n/a | yes |
| `region` | AWS region for this slice of the log archive. | `string` | n/a | yes |
| `region_code` | Three-letter region code (syd, mel, sgp), for names. | `string` | n/a | yes |
| `replicate_to` | Regions Security Lake replicates this region's data to (Melbourne for Sydney). Empty for none. | `list(string)` | `[]` | no |
| `replication_role_arn` | Role Security Lake uses to replicate. Required when replicate_to is set. | `string` | `null` | no |
| `retention_years` | Object Lock retention: seven years. | `number` | `7` | no |
| `security_lake_retention_days` | Security Lake keeps a searchable year; the seven-year record is in Control Tower's bucket and this archive (decision 0066). | `number` | `365` | no |
| `security_lake_source_version` | Security Lake source version. | `string` | `"2.0"` | no |
| `security_lake_sources` | Security Lake native sources collected from every account in this region. | `list(string)` | see `variables.tf` | no |

## Outputs

| Name | Description |
| --- | --- |
| `bucket_arn` | Log archive bucket for flow, DNS and access logs in this region. |
| `bucket_name` | Log archive bucket name. |
| `kms_key_arn` | Log archive key in this region. |
| `security_lake_arn` | Security Lake data lake ARN for this region. |
<!-- END_TF_DOCS -->
