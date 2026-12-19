---
status: accepted
date: 2026-12-19
owner: network team
clouds: azure
---

# 0006. Inspection

## Context

Each hub needs the switchable inspection slot from decision 0037.

## Decision

Azure Firewall Premium by default, Palo Alto Cloud NGFW as the bank’s choice, through routing intent.

Runs as a managed service in the hub, on the same Panorama rule base as everywhere else.

## Consequences

- The bank's Palo Alto rules come from the same Panorama rule base as everywhere else.
