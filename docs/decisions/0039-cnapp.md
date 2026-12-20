# 0039. CNAPP

## Context

Security needs one view of risk across three clouds, from code to runtime.

## Decision

Wiz across all three clouds in phase two, DSPM included, with native security services kept on.

One view of risk across clouds, from code to runtime.

## Consequences

- Not built in phase one; the connector is defined in policies/tooling.
- Native services such as Security Hub, Defender and SCC stay on, so findings appear in two places.
- Wiz owns the cloud asset inventory: every account, subscription and project, including newly vended ones. Logging coverage checks run against it.
