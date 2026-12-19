---
status: accepted
date: 2026-12-19
owner: identity team
clouds: azure
---

# 0013. Agent ID

## Context

Entra Agent ID has no resources in the azuread provider (3.10.0).

## Decision

Agent identity blueprints, their principals and agent identities are created with the `microsoft/msgraph` provider (0.6.0) in `modules/azure/agent-identity`. The blueprint trusts only the app's runtime managed identity through a federated credential.

The `azuread` provider (3.10.0) has no Agent ID resources. Blueprints are on Graph v1.0; agent identities are still on beta, so the module pins `api_version = "beta"` for that call only. Move to `azuread` resources when they ship.

## Consequences

- Agent identities use Graph beta for one call; move to azuread when it ships.
