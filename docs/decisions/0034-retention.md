# 0034. Retention

> Partly superseded by [0066](0066-log-retention.md) (log retention by copy).

## Context

Banks need records for investigations and regulators long after the event.

## Decision

Logs and backups kept seven years, locked against deletion.

Meets record-keeping and investigation needs for a bank.

## Consequences

- Log and backup storage grows for seven years, so it moves to cheaper tiers over time.
- Nobody, including administrators, can delete records before the lock expires.
