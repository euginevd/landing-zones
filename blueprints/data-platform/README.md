# data-platform

A team's own data lake, private and under a group-owned key, on top of the [shared base](../base/README.md). The account-level part comes from the base; only the workload part is here.

| Cloud | Workload part adds |
| --- | --- |
| AWS | One S3 bucket and Glue database per zone (`raw`, `curated` by default) in the primary region, with the account's KMS key and Bucket Keys, versioning, public access blocked and a TLS-only, own-key-only bucket policy. One Athena workgroup that writes encrypted results to the last zone and can't be overridden. App roles may use S3, Glue, Athena, Lake Formation data access, Step Functions, Lambda, EventBridge, SQS, SNS, DynamoDB, Kinesis, Firehose and EMR Serverless |
| Azure | An ADLS Gen2 account (hierarchical namespace) with one container per zone: no public access, no shared keys, infrastructure encryption, 30-day soft delete, a group-owned HSM key in its own private vault (`modules/azure/storage-key`), and private endpoints for `dfs`, `blob` and the vault. Critical lakes are geo-zone-redundant |
| GCP | One BigQuery dataset per zone and one lake bucket, both on an HSM key in Sydney with seven days of time travel, versioning, 30-day soft delete and public access prevention. Adds `bigquery.googleapis.com` to the project |

The team repo gets the lake's names as Actions variables (`LAKE_BUCKETS_JSON`, `GLUE_DATABASES_JSON`, `ATHENA_WORKGROUP` on AWS; `LAKE_STORAGE_ACCOUNT`, `LAKE_ZONES_JSON` on Azure; `LAKE_BUCKET`, `LAKE_DATASETS_JSON` on GCP). Pipelines, tables and transforms are the team's, in its own repo.
