# 0018. Placement

**Status:** Accepted, 19 December 2026

## Context

Teams would otherwise pick a cloud by preference, not by policy, regulation or contracts.

## Decision

The cloud workload placement standard recommends the cloud and region; the platform team approves.

The inputs, the rules in order, the output and who owns them are in the [placement standard](../standards/placement.md), so they're written once.

## Rationale

Placement follows policy, regulation and cloud agreements, not personal preference.

## Implications

- Every request gets a recommended cloud and region with reasons.
- Overrides are allowed but the reason is recorded.
