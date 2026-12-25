# 0021. Activity logs to Sentinel

**Status:** Accepted, 20 December 2026

Builds on [azure/0009](../azure/0009-logging.md) (operations and Sentinel workspaces).

## Context

ALZ sends every subscription's activity log to the operations workspace, which keeps 90 days. Only the platform subscriptions' activity logs reached Sentinel and the seven-year archive, so a team subscription's control-plane changes weren't in the SOC's view or the locked record ([0066](../0066-log-retention.md)).

### What banks use

Large banks put every subscription's activity log into the Sentinel workspace and keep long-term copies in a security data lake, the same shape as Security Lake on AWS ([aws/0024](../aws/0024-security-lake.md)). On Azure that's now the Sentinel data lake, generally available since 2025, with up to twelve years of low-cost retention.

## Decision

- The ALZ `Deploy-AzActivity-Log` policy points every subscription, current and future, at the Sentinel workspace instead of the operations workspace.
- A data export on the Sentinel workspace copies `AzureActivity` to the locked seven-year archive, so every subscription lands there with no per-subscription setting.
- The Sentinel data lake is switched on for long-term search, by hand in the Defender portal, because it has no Terraform resource yet.

## Rationale

Why: one place for the SOC, and the locked archive covers every subscription, not just the platform ones.

## Implications

- The operations team reads activity logs from the Sentinel workspace, through a reader role or a cross-workspace query.
- Activity log ingestion into Sentinel costs more than the operations workspace; activity logs are low volume.
- The archive gets hourly export files instead of diagnostic setting files.
