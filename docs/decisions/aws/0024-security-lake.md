# 0024. Security Lake

Dated 20 December 2026.

## Context

Logs and findings from every AWS account need to reach several tools without each tool building its own pipeline into every account. The Control Tower bucket holds raw CloudTrail and Config only, in AWS's own formats.

## Decision

Amazon Security Lake in sec-log-archive is the one normalised store for AWS: CloudTrail, VPC flow, DNS, Security Hub findings and the other native sources from every account, in OCSF. It keeps one searchable year ([0066](../0066-log-retention.md)); the seven-year record stays in the Control Tower archive and the regional archive.

Why: one normalised OCSF store across all accounts means a new account is covered with no extra pipeline, and a new tool subscribes once instead of reaching into every account.

What connects to it:

| Tool | How |
| --- | --- |
| Wiz | Reads from Security Lake as a subscriber |
| Sentinel | Stays on its AWS S3 connector for now; native ingestion from Security Lake is the likely next step |
| Threat hunting | Athena queries over OCSF across all accounts |

## Consequences

- A new tool gets a Security Lake subscriber, not access to every account.
- Security Lake storage and normalisation cost grows with log volume.
