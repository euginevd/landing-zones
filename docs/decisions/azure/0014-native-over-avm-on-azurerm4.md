# 0014. Native resources where AVM still needs azurerm 4.x

- Status: accepted
- Date: 2026-12-19
- Area: Azure

## Decision

The repo uses `azurerm` 5.16.0 everywhere. `avm-ptn-alz` (azapi only) and `avm-ptn-alz-sub-vending` (azapi only) are used as published. The ALZ management and Virtual WAN connectivity patterns (`avm-ptn-alz-management` 0.10.0 and `avm-ptn-alz-connectivity-virtual-wan` 0.19.0) still require `azurerm ~> 4.0`, so `30-logging` and `50-network` build the same design with native `azurerm` 5.x resources.

## Why

One root can only load one version of a provider, and pinning Azure layers back to 4.x would leave them on an end-of-life major. The native code follows the AVM pattern's resource layout and names, so moving to the AVM modules once they support 5.x is a `moved` block exercise.
