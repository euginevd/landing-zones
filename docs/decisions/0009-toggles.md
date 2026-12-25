# 0009. Cost toggles

**Status:** Accepted, 19 December 2026

## Context

Firewalls and NAT gateways are the biggest fixed platform costs, and not every environment needs them.

## Decision

Firewalls and NAT behind per-environment toggles.

## Rationale

Pay for inspection where the risk calls for it, not everywhere.

## Implications

- Inspection can be turned off where the risk is low, such as sandbox.
- Turning a toggle off is a reviewed change, like any other.
