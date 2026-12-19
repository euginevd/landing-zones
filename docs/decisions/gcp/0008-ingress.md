---
status: accepted
date: 2026-12-19
owner: network team
clouds: gcp
---

# 0008. Ingress

## Context

Apps need public entry points without public endpoints in team projects.

## Decision

Global external Application Load Balancer with Cloud Armor, reaching apps through Private Service Connect.

No public endpoints in team projects, like the other clouds.

## Consequences

- Team projects have no public endpoints.
