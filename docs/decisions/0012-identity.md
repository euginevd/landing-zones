---
status: accepted
date: 2026-12-19
owner: identity team
clouds: aws, azure, gcp
---

# 0012. Identity

## Context

People need access to three clouds, granted and removed in one place.

## Decision

Microsoft Entra ID as the single identity provider; the identity team owns the tenant, the landing zone owns cloud access and team groups as code (docs/spec/identity.md).

One place to grant and remove access across all clouds.

## Consequences

- The identity team owns the Entra tenant; the landing zone owns cloud access and team groups as code.
- A leaver loses access to every cloud at once.
