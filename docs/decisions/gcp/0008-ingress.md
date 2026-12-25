# 0008. Ingress

**Status:** Accepted, 19 December 2026

## Context

Apps need public entry points without public endpoints in team projects.

## Decision

Global external Application Load Balancer with Cloud Armor, reaching apps through Private Service Connect.

## Rationale

No public endpoints in team projects, like the other clouds.

## Implications

- Team projects have no public endpoints.
