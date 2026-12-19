---
status: accepted
date: 2026-12-19
owner: platform team
clouds: azure
---

# 0016. Operations feed

## Context

Baseline alerts must keep pace with ALZ upgrades, and Datadog needs Azure data without Azure holding Datadog keys.

## Decision

Azure Monitor Baseline Alerts come from the Azure Landing Zones Library (`platform/amba` 2026.10.0) as a `bank-amba` architecture on the existing groups, deployed with `avm-ptn-alz` in `40-security`, using one bring-your-own action group. That action group, and a data export rule on the operations workspace, send alerts and logs to Event Hubs that Datadog's Azure integration reads. Patching uses Update Manager rings assigned by policy across the bank, picked by a `patch-ring` tag, and covers Arc servers the same way.

AMBA through the library stays in step with ALZ upgrades and is tried on the same terms. Event Hubs keep Datadog API keys out of Azure, and Datadog reads with an Entra identity.

## Consequences

- Alerts and logs reach Datadog through Event Hubs.
- Patching runs in Update Manager rings by tag, Arc servers included.
