# aws/log-archive-region

One region's slice of the log archive in sec-log-archive: an Object Lock (compliance, seven years) bucket for VPC flow logs, DNS query logs and access logs, encrypted with a regional KMS key, and Amazon Security Lake collecting every account's logs and findings in OCSF, kept one year as the searchable copy.

## Sentinel feed

`sentinel` (off by default) feeds the bucket to Microsoft Sentinel's AWS S3 connector (decision 0040), following [Microsoft's setup guide](https://learn.microsoft.com/en-us/azure/sentinel/connect-aws-configure-environment):

- one SQS queue per log type, encrypted with the archive key, with its own dead-letter queue; only the feed's bucket may send to it;
- S3 notifications from the bucket straight to the queues, one prefix each: `vpcflowlogs/` (VPC flow logs) and `guardduty/` (GuardDuty findings);
- an `OIDC_lz-sentinel-<region>` role trusted only through Sentinel's Entra issuer, Sentinel's audience and the `MicrosoftSentinel_<workspace ID>` session name. It may get objects under those prefixes, decrypt with the archive key, and receive, delete and change visibility on those queues; nothing else;
- Sentinel's OIDC provider, unless `oidc_provider_arn` names one. It is global, so create it once per account; where Defender for Cloud already has one, pass its ARN and add Sentinel's audience to it.

`sentinel.cloudtrail` is opt-in: it makes a queue and grants read and decrypt on a prefix of another bucket, such as Control Tower's, but doesn't add notifications or change that bucket's or key's policies. `guardduty_account_id` lets GuardDuty in that account write findings under `guardduty/` and encrypt them with the archive key.

<!-- BEGIN_TF_DOCS -->
## Inputs

| Name | Description | Type | Default | Required |
| --- | --- | --- | --- | --- |
| `account_id` | The sec-log-archive account ID. | `string` | n/a | yes |
| `central_for_regions` | Other regions whose logs land here because they have no archive of their own (Singapore, in Sydney; decision 0084). GuardDuty in them may export here, and CloudWatch Logs copies made from them are encrypted with the archive key. | `list(string)` | `[]` | no |
| `guardduty_account_id` | GuardDuty delegated admin (sec-security-tooling). Set, its detectors may export findings under guardduty/ in this bucket. Null for none. | `string` | `null` | no |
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
| `sentinel` | Microsoft Sentinel's AWS S3 connector (decision 0040): the workspace ID (GUID), an existing Sentinel OIDC provider ARN (null creates it; create it once per account), the log types read from this bucket, and an opt-in CloudTrail bucket. Null builds nothing. | `object` (see `variables.tf`) | `null` | no |

## Outputs

| Name | Description |
| --- | --- |
| `bucket_arn` | Log archive bucket for flow, DNS and access logs in this region. |
| `bucket_name` | Log archive bucket name. |
| `central_log_group_prefix` | Where CloudWatch puts the log groups it copies from regions with no archive of their own. |
| `kms_key_arn` | Log archive key in this region. |
| `security_lake_arn` | Security Lake data lake ARN for this region. |
| `sentinel` | What Sentinel's AWS S3 connectors need: the role ARN and a queue URL per log type. Null when sentinel is unset. |
<!-- END_TF_DOCS -->
