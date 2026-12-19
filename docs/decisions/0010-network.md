---
status: accepted
date: 2026-12-19
owner: network team
clouds: aws, azure, gcp
---

# 0010. Network patterns

## Context

Traffic in and out of the bank, and between workloads, needs to be inspected and audited.

## Decision

Centralised ingress, egress and east-west inspection as standard; exceptions such as direct ingress or peering by approval.

One place to inspect and audit traffic, with room to go direct where cost or latency justify it.

## Consequences

- All traffic passes one inspection point per region by default.
- Direct ingress or peering needs approval and a recorded reason.
