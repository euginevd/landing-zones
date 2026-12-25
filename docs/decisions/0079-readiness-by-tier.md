# 0079. Readiness by tier

**Status:** Accepted, 23 December 2026

Adds to [0008](0008-resilience.md).

## Context

A DR test proves a tier once or twice a year. Between tests, only AWS registered workloads with a readiness view, and no cloud flagged a workload drifting out of its tier. The three clouds' readiness views don't offer the same things: Resilience Hub takes RTO and RPO, Resiliency in Azure's GA goals take zonal resiliency only, and Google Cloud Backup and DR has backup plans but no RTO.

## Decision

Every blueprint, through its shared base, registers critical and important workloads with its cloud's readiness view and adds a detective check, from one module per cloud (`modules/<cloud>/resilience-readiness`). Standard workloads get nothing, since their DR test and backups cover them.

- AWS: a Resilience Hub policy with the tier's RTO, RPO and backup interval, and a service that finds resources by `app-code`. AWS Config managed rules flag tier-tagged resources with no recovery point inside one backup interval plus an hour, and Security Hub CSPM collects the results.
- Azure: a service group holding the subscription, with a zonal resiliency goal on the GA API, and an audit of the built-in zone resilience initiative. Audit events go to Sentinel through the activity log.
- Google Cloud: the existing backup plan per tier, plus a log-based alert on failed scheduled backups. Security Command Center already flags plans being removed or weakened.

Each cloud uses only what its GA API and the pinned providers support. Where a target can't be expressed, the resilience standard says so instead of approximating it.

## Alternatives

- Azure preview goal APIs with regional objectives: rejected, since a preview API in a bank's landing zone can change under us and can't express the critical RPO.
- An EventBridge rule on Resilience Hub assessment results: not possible, as Resilience Hub sends only CloudTrail API events to EventBridge.

## Implications

- Readiness drift shows between DR tests on all three clouds, and a missed recovery point raises a finding or alert.
- RTO and RPO are checked by Resilience Hub only. Azure's regional RTO and RPO goals are preview-only and can't express a 5-minute RPO, and Backup and DR has no RTO, so on those clouds the DR test stays the only proof of the targets.
- The Azure workload identity needs rights to create service groups and add members. The GCP alert notifies only channels the platform passes, and no Sentinel rule raises an incident on Azure audit events yet. Both are follow-ups in the platform layers.
- Readiness doesn't replace the DR test: a workload has met its tier only once its test has.
