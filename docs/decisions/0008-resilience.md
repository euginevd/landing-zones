# 0008. Resilience

> Added to by [0071](0071-important-tier.md): what the important tier gets, and who goes without.

## Context

Workloads differ in how much downtime the business can take, and recovery data must stay in Australia.

## Decision

Three tiers: active-active across Sydney and Melbourne, warm standby in Melbourne, or restore from immutable backups held in Melbourne.

Recovery effort matches business impact, and data stays in Australia.

## Consequences

- Each workload picks a tier at request time; critical prod apps can't run in one region.
- Melbourne is the recovery region for all tiers.
