---
status: accepted
date: 2026-12-19
owner: security engineering
clouds: gcp
---

# 0009. Logging

## Context

Every project must log from day one, and teams mustn't be able to turn it off.

## Decision

Org-level sinks to locked log buckets in sec-log-archive, exported to Sentinel.

Every project logs from day one, and teams can’t turn it off.

## Consequences

- Teams can't turn logging off.
- Logs are also exported to Sentinel.
