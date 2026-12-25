# 0006. Core network

**Status:** Accepted, 19 December 2026

## Context

Three regions and on-premises need one routed network.

## Decision

Cloud WAN, with Transit Gateway only where a region needs local routing.

## Rationale

One policy for a three-region network instead of peered hubs.

## Implications

- One Cloud WAN policy instead of peered hubs.
- Transit Gateway only where a region needs local routing.
