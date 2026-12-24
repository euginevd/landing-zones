# AWS 30-logging

Central logs for every account. Spec: docs/spec/aws.md section 4.

## What it builds

| Piece | What it does |
| --- | --- |
| Organisation CloudTrail, Config aggregator | Come from Control Tower, not this layer |
| Log archive bucket | In sec-log-archive, in Sydney and Melbourne, Object Lock for seven years |
| Amazon Security Lake | Collects every account's logs and findings in OCSF, in Sydney and Melbourne |
| Central log rule | In Sydney: CloudWatch copies every Singapore log group, in every account, to `/lz/central/` in sec-log-archive as logs arrive (decision 0084) |
| Observability sink | In every region: the live view of each account's metrics, logs and traces. It stores nothing |
| Sentinel feed | Off until `sentinel` is set: one KMS-encrypted SQS queue per log type with a dead-letter queue, S3 notifications on the archive bucket, and an `OIDC_lz-sentinel-<region>` role that Microsoft Sentinel's AWS S3 connector assumes. Sydney creates the Sentinel OIDC provider; the other regions trust it (decision 0040) |
| GuardDuty export grant | Off until `guardduty_export` is set: GuardDuty in sec-security-tooling may write findings under `guardduty/` with the archive key |

## State and regions

One folder per region (`sydney`, `melbourne`, `singapore`), each its own state. Only `region.tf` differs between Sydney and Melbourne. Singapore has the observability sink and nothing else, because its logs land in Sydney ([decision 0084](../../../docs/decisions/0084-singapore-logs.md)).

## By hand

Before Sydney's first apply, turn on trusted access for CloudWatch in the management account's console. The console makes the service-linked role the central log rule needs, and Terraform doesn't.

Feeding Sentinel takes values from Azure: set `sentinel` to `{ workspace_id = <sentinel_workspace_guid from platform/azure/30-logging> }`, apply Sydney first, then copy each region's `sentinel_feed` output into `aws_feeds` there. If Defender for Cloud already made the `sts.windows.net/33e01921-.../` provider, pass its ARN as `oidc_provider_arn` and add Sentinel's audience to it instead of creating a second one.

VPC flow logs are read from `vpcflowlogs/`. Flow logs written by `team-vpc` today go to the bucket root (`AWSLogs/`), next to DNS query logs, so the flow log feed only fills once flow logs are written under that prefix. CloudTrail is opt-in (`sentinel.cloudtrail`, Sydney only): it lives in Control Tower's bucket, whose notifications and key policy this layer doesn't change, and Microsoft's guide doesn't cover Control Tower's bucket.

## Done when

An action in any account shows up in Log Archive. Tested by `sydney/tests/logging.tftest.hcl`.
