# 0005. Core network

**Status:** Accepted, 19 December 2026

## Context

Several regions and on-premises sites need one routed network.

## Decision

Virtual WAN with a secured hub per region.

## Rationale

Microsoft recommends it for several regions and on-premises sites, and it mirrors Cloud WAN.

## Implications

- One routing model across regions and on-premises, like Cloud WAN in AWS.
