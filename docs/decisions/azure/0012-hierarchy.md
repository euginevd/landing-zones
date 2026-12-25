# 0012. Hierarchy then policy

**Status:** Accepted, 19 December 2026

## Context

ALZ policies need resource IDs from the logging and network layers, which come after the org layer.

## Decision

`10-org` creates the management groups only, from a group architecture whose groups use an empty archetype. `40-security` assigns the ALZ archetypes to the same groups (`exists: true`) once the Log Analytics workspace, DNS zones and DDoS plan that ALZ policies point at exist. Hierarchy settings require management group write access to create groups, and send new subscriptions to Decommissioned. AVM telemetry is off.

## Rationale

The ALZ DeployIfNotExists policies need resource IDs from the logging and network layers, which come after the org layer in the build order. Splitting it keeps the layers in order without placeholder IDs. A subscription created outside vending lands where policy blocks every new resource, until vending places it or it is cancelled.

## Implications

- The layers stay in order with no placeholder IDs.
- A subscription created outside vending lands in Decommissioned, where policy blocks new resources.
