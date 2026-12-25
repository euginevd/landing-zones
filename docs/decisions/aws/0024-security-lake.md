# 0024. Security Lake

**Status:** Accepted, 20 December 2026

Singapore is left out by [0084](../0084-singapore-logs.md): the lake would keep Confidential logs there.

## Context

Logs and findings from every AWS account need to reach several tools without each tool building its own pipeline into every account. The Control Tower bucket holds raw CloudTrail and Config only, in AWS's own formats.

## Decision

Amazon Security Lake in sec-log-archive is the one normalised store for AWS: CloudTrail, VPC flow, DNS, Security Hub findings and the other native sources from every account, in OCSF. It keeps one searchable year ([0066](../0066-log-retention.md)); the seven-year record stays in the Control Tower archive and the regional archive.

Sources switched on in every account, in Sydney and Melbourne (`modules/aws/log-archive-region`):

| Source | What it records |
| --- | --- |
| CloudTrail management events | Every API call that changes or reads configuration |
| CloudTrail S3 data events | Reads and writes to S3 objects |
| CloudTrail Lambda data events | Lambda function invocations |
| VPC Flow Logs | Network traffic in and out of every VPC |
| Route 53 Resolver query logs | DNS lookups from every VPC |
| Security Hub findings | Findings from GuardDuty, Inspector, Macie and Security Hub controls |
| EKS audit logs | Kubernetes API activity |
| WAF logs | Requests seen by AWS WAF |

Anything else (on-premises, SaaS or another tool's output) can be added as a custom source in OCSF.

What connects to it:

| Tool | How |
| --- | --- |
| Wiz | Reads from Security Lake as a subscriber |
| Sentinel | Stays on its AWS S3 connector for now; native ingestion from Security Lake is the likely next step |
| Threat hunting | Athena queries over OCSF across all accounts |

## Rationale

Why: without the lake, every log source would have to be wired into the SIEM and the CNAPP separately, for every account. With it, each source lands once in OCSF, a new account is covered with no extra pipeline, and a new tool subscribes once.

## Implications

- A new tool gets a Security Lake subscriber, not access to every account.
- Security Lake storage and normalisation cost grows with log volume.
