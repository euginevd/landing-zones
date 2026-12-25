# 0053. Observability

**Status:** Accepted, 19 December 2026

## Context

Three native consoles give three partial views of health.

## Decision

Datadog for the platform and every app, fed by native monitoring.

## Rationale

One view of health across clouds, instead of three native consoles.

## Implications

- Native monitoring still collects the data; Datadog reads it.
- One dashboard and alerting setup across clouds.
