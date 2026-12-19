# 0016. AMBA from the library, and Datadog through Event Hubs

- Status: accepted
- Date: 2026-12-19
- Area: Azure

## Decision

Azure Monitor Baseline Alerts come from the Azure Landing Zones Library (`platform/amba` 2026.10.0) as a `bank-amba` architecture on the existing groups, deployed with `avm-ptn-alz` in `40-security`, using one bring-your-own action group. That action group, and a data export rule on the operations workspace, send alerts and logs to Event Hubs that Datadog's Azure integration reads. Patching uses Update Manager rings assigned by policy across the bank, picked by a `patch-ring` tag, and covers Arc servers the same way.

## Why

AMBA through the library stays in step with ALZ upgrades and is tried on the same terms. Event Hubs keep Datadog API keys out of Azure, and Datadog reads with an Entra identity.
