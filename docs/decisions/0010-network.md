# 0010. Network patterns

**Status:** Accepted, 19 December 2026

## Context

Traffic in and out of the group, and between workloads, needs to be inspected and audited.

## Decision

Centralised ingress, egress and east-west inspection as standard; exceptions such as direct ingress or peering by approval.

## Rationale

One place to inspect and audit traffic, with room to go direct where cost or latency justify it.

## Implications

- All traffic passes one inspection point per region by default.
- Direct ingress or peering needs approval and a recorded reason.
