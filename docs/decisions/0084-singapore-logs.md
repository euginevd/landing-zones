# 0084. Singapore's logs

**Status:** Accepted, 24 December 2026

Closes the point [0083](0083-confidential-residency.md) left open. Adds to [aws/0024](aws/0024-security-lake.md) and [0066](0066-log-retention.md).

## Context

The platform's logs are Confidential, and GR-08 keeps Confidential data in Sydney and Melbourne. The design had a log archive and a Security Lake in Singapore, so the pipeline would refuse them.

## Decision

Singapore has no log store of its own. Its logs land in the central log archive account, in Sydney:

| Log | How it gets to Sydney | What stays in Singapore |
| --- | --- | --- |
| CloudTrail and Config | Control Tower's one organisation trail and its central bucket, as before | Nothing |
| VPC flow logs | Written straight to Sydney's archive bucket | Nothing |
| GuardDuty findings | Exported straight to Sydney's archive bucket | Nothing in S3 |
| Firewall logs | CloudWatch copies them as they arrive | One day, the shortest CloudWatch allows |
| Bedrock model calls | The same. Bedrock only logs inside its own region | One day |
| Any other CloudWatch log group, in any account | The same rule covers every one | As long as its owner sets |
| Security Lake | Not switched on in Singapore | Nothing |

GR-08 doesn't change, and nothing gets an exception.

## Rationale

**Why no Security Lake:** it always keeps a bucket in the region it collects from, even when it copies to another one. A short life for that bucket would still put Confidential logs in Singapore, which GR-08 refuses.

**Why the one-day copies pass:** Confidential workloads can't be in Singapore, so these are the logs of Public and Internal ones, and of the shared network, which is Internal.

## Alternatives

- An exception to GR-08 for platform logs. It would loosen the rule for the data it's there to protect.
- Tag the Singapore archive `internal`. The logs would be the same, so the tag would be wrong.

## Implications

- Singapore's DNS lookups, S3 and Lambda data events, WAF requests and any EKS audit logs that don't go to CloudWatch have no central copy, because only Security Lake collects them. A workload that needs one has to send it to Sydney itself.
- Bedrock leaves any prompt or answer over 100 KB out of the CloudWatch log, because the larger ones need a bucket in Singapore.
- The CloudWatch copies in Sydney are encrypted with the archive key. They don't have the seven-year lock the archive bucket has.
- S3 server access logs have to start in their own region. Nothing in this repo makes them: CloudTrail covers S3. If a workload adds them, their bucket holds the workload's own class of data, expires after a day and copies to Sydney.
- Sending logs between regions costs data transfer.
- `platform/aws/30-logging/singapore` keeps only the live view that lets operators see each account's metrics and logs. It stores nothing, so it's tagged `internal`.
- AWS's guides don't say whether flow logs can go to a bucket in another region, and nothing is deployed to prove it. [First deploy checks](../runbooks/first-deploy-checks.md) has a row for it. If they can't, they go through CloudWatch like the firewall logs.
