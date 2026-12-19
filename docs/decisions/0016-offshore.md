---
status: accepted
date: 2026-12-19
owner: security engineering
clouds: aws, azure, gcp
---

# 0016. Offshore access

## Context

Part of the engineering team works from Bengaluru, and production customer data must stay under Australian obligations.

## Decision

Engineers in Bengaluru work on all code but never see production customer data.

Meets data residency and privacy obligations.

## Consequences

- Offshore engineers work on all code but have no route to production customer data.
