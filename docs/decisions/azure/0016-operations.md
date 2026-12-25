# 0016. Operations feed

**Status:** Accepted, 19 December 2026

## Context

Baseline alerts must keep pace with ALZ upgrades, and Datadog needs Azure data without Azure holding Datadog keys.

## Decision

Azure Monitor Baseline Alerts come from the Azure Landing Zones Library (`platform/amba` 2026.10.0) as a `reef-amba` architecture on the existing groups, deployed with `avm-ptn-alz` in `40-security`, using one bring-your-own action group. That action group, and a data export rule on the operations workspace, send alerts and logs to Event Hubs that Datadog's Azure integration reads. Patching uses Update Manager rings assigned by policy across the group, picked by a `patch-ring` tag, and covers Arc servers the same way.

## Rationale

AMBA through the library stays in step with ALZ upgrades and is tried on the same terms. Event Hubs keep Datadog API keys out of Azure, and Datadog reads with an Entra identity.

## Implications

- Alerts and logs reach Datadog through Event Hubs.
- Patching runs in Update Manager rings by tag, Arc servers included.
