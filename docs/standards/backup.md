---
policy: Information Security Policy v3.2
owner: Technology Risk
reviewed: 2026-12-19
next-review: 2027-12-19
phase: phase two
---

# Backup standard

| Tier (tag `backup`) | Frequency | Local retention | Central copy | Retention in central vault |
| --- | --- | --- | --- | --- |
| `tier-critical` | Hourly and daily | 35 days | Melbourne, daily | 7 years (monthly copies) |
| `tier-important` | Daily | 35 days | Melbourne, daily | 1 year, plus 7 years monthly |
| `tier-standard` | Daily | 14 days | Melbourne, weekly | 90 days |

- Central vaults are immutable: AWS Backup Vault Lock in compliance mode, Azure immutable vaults locked, GCP backup vaults with enforced retention.
- Keys: a multi-region customer-managed key in each cloud.
- Native backup services cover managed services; Commvault covers servers and databases across clouds.
- Restore tests run on the DR test schedule in resilience.md.

Enforced by: AWS backup policies, Azure Policy for backup, GCP backup plans by label, and the detective control GR-14.
