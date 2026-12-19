---
status: accepted
date: 2026-12-19
owner: network team
clouds: aws
---

# 0007. Network testing

## Context

Network changes need testing before prod.

## Decision

Non-prod Cloud WAN segment, no separate non-prod network account.

A copy of the network is expensive and drifts.

## Consequences

- A non-prod Cloud WAN segment.

## Alternatives

- A separate non-prod network account: expensive, and it drifts.
