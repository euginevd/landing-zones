---
status: accepted
date: 2026-12-19
owner: security engineering
clouds: aws, azure, gcp
---

# 0055. Private access

## Context

Staff need private apps without a flat VPN into the network.

## Decision

Palo Alto Prisma Access for staff access to private apps, app by app; no VPN.

Checks the person and device for every app, on the same platform as the firewalls.

## Consequences

- Prisma Access checks the person and device for every app, on the same platform as the firewalls.
- No VPN.
