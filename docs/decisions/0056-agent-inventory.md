---
status: accepted
date: 2026-12-19
owner: security engineering
clouds: aws, azure, gcp
---

# 0056. AI agent inventory

## Context

Agents run in three clouds, and each needs an owner and known access.

## Decision

One inventory in ServiceNow, fed by each cloud’s agent registry, with Wiz finding unregistered agents.

Every agent has an owner and known access, whichever cloud it runs in.

## Consequences

- One inventory in ServiceNow, fed by each cloud's agent registry.
- Wiz finds agents nobody registered.
