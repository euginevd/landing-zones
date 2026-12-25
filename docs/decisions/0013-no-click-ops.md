# 0013. No click ops

**Status:** Accepted, 19 December 2026

## Context

Auditors and APRA expect every change to be reviewed, recorded and repeatable.

## Decision

Changes only through GitHub; people get read-only console access; only the deploy identity writes; break-glass is logged and alarmed; sandbox excepted.

## Rationale

Every change is reviewed, auditable and repeatable, as auditors and APRA expect, and the rule is enforced, not just written down.

## Implications

- People get read-only consoles; only the deploy identity writes.
- Break-glass use is logged and alarmed.
- Sandbox is the exception.
