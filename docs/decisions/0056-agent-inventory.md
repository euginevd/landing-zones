# 0056. AI agent inventory

**Status:** Accepted, 19 December 2026

## Context

Agents run in three clouds, and each needs an owner and known access.

## Decision

One inventory in the ServiceNow CMDB ([0065](0065-itsm.md)), fed by each cloud’s agent registry, with Wiz finding unregistered agents.

## Rationale

Every agent has an owner and known access, whichever cloud it runs in.

## Implications

- One inventory in ServiceNow, fed by each cloud's agent registry.
- Wiz finds agents nobody registered.
