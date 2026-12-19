---
status: accepted
date: 2026-12-19
owner: security engineering
clouds: aws, azure, gcp
---

# 0013. No click ops

## Context

Auditors and APRA expect every change to be reviewed, recorded and repeatable.

## Decision

Changes only through GitHub; people get read-only console access; only the deploy identity writes; break-glass is logged and alarmed; sandbox excepted.

Every change is reviewed, auditable and repeatable, as auditors and APRA expect, and the rule is enforced, not just written down.

## Consequences

- People get read-only consoles; only the deploy identity writes.
- Break-glass use is logged and alarmed.
- Sandbox is the exception.
