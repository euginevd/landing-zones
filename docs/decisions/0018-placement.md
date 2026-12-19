---
status: accepted
date: 2026-12-19
owner: cloud centre of excellence
clouds: aws, azure, gcp
---

# 0018. Placement

## Context

Teams would otherwise pick a cloud by preference, not by policy, regulation or contracts.

## Decision

The cloud workload placement standard recommends the cloud and region; the platform team approves.

Placement follows policy, regulation and cloud agreements, not personal preference.

The inputs, the rules in order, the output and who owns them are in the [placement standard](../standards/placement.md), so they're written once.

## Consequences

- Every request gets a recommended cloud and region with reasons.
- Overrides are allowed but the reason is recorded.
