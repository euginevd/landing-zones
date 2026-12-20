# 0024. Security Lake

Dated 20 December 2026.

## Context

Logs and findings from every AWS account need to reach several tools (Sentinel, Wiz, threat hunting) without each tool building its own pipeline into every account. The Control Tower bucket holds raw CloudTrail and Config only, in AWS's own formats.

## Decision

Amazon Security Lake in sec-log-archive is the one normalised feed for AWS: CloudTrail, VPC flow, DNS, Security Hub findings and the other native sources from every account, in OCSF. Tools subscribe to it instead of reaching into accounts.

- It keeps one searchable year ([0066](../0066-log-retention.md)); the seven-year record stays in the Control Tower archive and the regional archive.
- Wiz reads cloud events from the lake as a subscriber; it doesn't write into it. Public sources (AWS's partner list, December 2026) only list Wiz as a source, so confirm the subscriber feature in the Wiz portal at onboarding.
- Sentinel reads AWS through its AWS S3 connector until Microsoft ships a supported Security Lake connector; the published Security Lake pattern is a custom Lambda and Event Hubs pipeline, and Microsoft doesn't support it.

Why: OCSF is the format security tools are converging on, and one subscribed feed scales to hundreds of accounts better than a pipeline per tool.

## Consequences

- A new tool gets a Security Lake subscriber, not access to every account.
- Athena queries over OCSF work across all accounts for a year.
- Security Lake storage and normalisation cost grows with log volume.
