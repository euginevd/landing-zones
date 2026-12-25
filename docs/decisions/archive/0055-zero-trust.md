# 0055. Private access

**Status:** Withdrawn 20 December 2026: staff access to apps is out of landing zone scope.

## Context

Staff need private apps without a flat VPN into the network.

## Decision

Palo Alto Prisma Access for staff access to private apps, app by app; no VPN.

## Rationale

Checks the person and device for every app, on the same platform as the firewalls.

## Implications

- Prisma Access checks the person and device for every app, on the same platform as the firewalls.
- No VPN.
