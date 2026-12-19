---
status: accepted
date: 2026-12-19
owner: platform team
clouds: aws, azure, gcp
---

# 0048. Backup

## Context

Backups must survive ransomware and span clouds and on-premises.

## Decision

Commvault with an immutable copy; Rubrik as the alternative.

One ransomware-proof backup across clouds and on-premises.

## Consequences

- One backup tool across clouds and on-premises.
- The immutable copy can't be deleted by a compromised admin.

## Alternatives

- Rubrik.
