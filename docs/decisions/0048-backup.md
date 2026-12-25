# 0048. Backup

**Status:** Accepted, 19 December 2026

## Context

Backups must survive ransomware and span clouds and on-premises.

## Decision

Commvault with an immutable copy; Rubrik as the alternative.

## Rationale

One ransomware-proof backup across clouds and on-premises.

## Alternatives

- Rubrik.

## Implications

- One backup tool across clouds and on-premises.
- The immutable copy can't be deleted by a compromised admin.
- 23 December 2026: clean restores after ransomware land in an isolated recovery environment per cloud ([decision 0078](0078-clean-recovery.md)).
