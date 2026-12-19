---
status: accepted
date: 2026-12-19
owner: network team
clouds: azure
---

# 0005. Core network

## Context

Several regions and on-premises sites need one routed network.

## Decision

Virtual WAN with a secured hub per region.

Microsoft recommends it for several regions and on-premises sites, and it mirrors Cloud WAN.

## Consequences

- One routing model across regions and on-premises, like Cloud WAN in AWS.
