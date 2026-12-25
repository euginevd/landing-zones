# 0009. Logging

**Status:** Accepted, 19 December 2026

## Context

Every project must log from day one, and teams mustn't be able to turn it off.

## Decision

Org-level sinks to locked log buckets in sec-log-archive, exported to Sentinel.

## Rationale

Every project logs from day one, and teams can’t turn it off.

## Implications

- Teams can't turn logging off.
- Logs are also exported to Sentinel.
