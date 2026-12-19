---
status: accepted
date: 2026-12-19
owner: network team
clouds: aws
---

# 0006. Core network

## Context

Three regions and on-premises need one routed network.

## Decision

Cloud WAN, with Transit Gateway only where a region needs local routing.

One policy for a three-region network instead of peered hubs.

## Consequences

- One Cloud WAN policy instead of peered hubs.
- Transit Gateway only where a region needs local routing.
