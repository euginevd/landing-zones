# 0056. AI agent inventory

## Context

Agents run in three clouds, and each needs an owner and known access.

## Decision

One inventory in the ServiceNow CMDB ([0065](0065-itsm.md)), fed by each cloud’s agent registry, with Wiz finding unregistered agents.

Every agent has an owner and known access, whichever cloud it runs in.

## Consequences

- One inventory in ServiceNow, fed by each cloud's agent registry.
- Wiz finds agents nobody registered.
