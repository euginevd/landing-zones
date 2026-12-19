---
status: accepted
date: 2026-12-19
owner: security engineering
clouds: aws, azure, gcp
---

# 0047. Certificates

## Context

Expired certificates are a common cause of outages.

## Decision

Venafi, now part of CyberArk, for inventory and automatic renewal.

Expired certificates are a common cause of outages.

## Consequences

- Renewals are automatic, and the inventory shows what expires next.
