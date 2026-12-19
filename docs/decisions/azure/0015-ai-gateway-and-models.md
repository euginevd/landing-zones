# 0015. AI gateway placement and the first approved models

- Status: accepted; model list and regions superseded by [0018](0018-approved-models.md)
- Date: 2026-12-19
- Area: Azure

## Decision

The shared AI gateway is built in `50-network/sydney` (infra-ai-platform subscription), not in `40-security`, because it needs the central Private Link zones and a hub connection. Teams reach models only through it: the gateway admits each app's agent runtime identity by Entra client ID, enforces the team's approved deployments and token limit, and calls the models with its own managed identity. The first approved models are `gpt-4.1`, `gpt-4.1-mini` and `text-embedding-3-large`, as regional `Standard` deployments in Australia East and Southeast. GR-13 (custom policy, live across the bank) refuses any other model and any Global or Data Zone SKU.

## Why

Regional deployments keep prompts and completions in Australia, which customer data needs. Newer models often launch as Global or Data Zone only, and regional availability in Australia changes month to month, so the list is a variable checked against Microsoft's regional availability page before each change, and the plan stops if a model isn't on the GR-13 list. Foundry connects to the gateway with Entra (`AAD`) auth; the Foundry connection API doesn't yet accept a project managed identity type for API Management connections.
