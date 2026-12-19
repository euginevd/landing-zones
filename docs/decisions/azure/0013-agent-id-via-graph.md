# 0013. Entra Agent ID through the msgraph provider

- Status: accepted
- Date: 2026-12-19
- Area: Azure

## Decision

Agent identity blueprints, their principals and agent identities are created with the `microsoft/msgraph` provider (0.6.0) in `modules/azure/agent-identity`. The blueprint trusts only the app's runtime managed identity through a federated credential.

## Why

The `azuread` provider (3.10.0) has no Agent ID resources. Blueprints are on Graph v1.0; agent identities are still on beta, so the module pins `api_version = "beta"` for that call only. Move to `azuread` resources when they ship.
