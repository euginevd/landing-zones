---
status: accepted
date: 2026-12-19
owner: platform team
clouds: aws, azure, gcp
---

# 0053. Observability

## Context

Three native consoles give three partial views of health.

## Decision

Datadog for the platform and every app, fed by native monitoring.

One view of health across clouds, instead of three native consoles.

## Consequences

- Native monitoring still collects the data; Datadog reads it.
- One dashboard and alerting setup across clouds.
