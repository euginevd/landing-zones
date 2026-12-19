---
status: accepted
date: 2026-12-19
owner: platform team
clouds: azure
supersedes: azure/0001 (logging and Virtual WAN)
---

# 0014. Native resources

> Supersedes [azure/0001](../azure/0001-base.md) (logging and Virtual WAN).

## Context

Two AVM patterns still need azurerm 4.x, and one root can only load one provider version.

## Decision

The repo uses `azurerm` 5.16.0 everywhere. `avm-ptn-alz` (azapi only) and `avm-ptn-alz-sub-vending` (azapi only) are used as published. The ALZ management and Virtual WAN connectivity patterns (`avm-ptn-alz-management` 0.10.0 and `avm-ptn-alz-connectivity-virtual-wan` 0.19.0) still require `azurerm ~> 4.0`, so `30-logging` and `50-network` build the same design with native `azurerm` 5.x resources.

One root can only load one version of a provider, and pinning Azure layers back to 4.x would leave them on an end-of-life major. The native code follows the AVM pattern's resource layout and names, so moving to the AVM modules once they support 5.x is a `moved` block exercise.

## Consequences

- 30-logging and 50-network use native azurerm 5.x resources laid out like the AVM pattern.
- Moving to AVM later is a moved-block exercise.

## Alternatives

- Pin Azure layers to azurerm 4.x: an end-of-life major.
