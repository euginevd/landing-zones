# 0006. Inspection

**Status:** Accepted, 19 December 2026

## Context

Each hub needs the switchable inspection slot from decision 0037.

## Decision

Azure Firewall Premium by default, Palo Alto Cloud NGFW as the group’s choice, through routing intent.

## Rationale

Runs as a managed service in the hub, on the same Panorama rule base as everywhere else.

## Implications

- The group's Palo Alto rules come from the same Panorama rule base as everywhere else.
