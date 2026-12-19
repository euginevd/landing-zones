---
status: accepted
date: 2026-12-19
owner: security engineering
clouds: azure
supersedes: azure/0015 (model list and regions)
---

# 0018. Approved models

> Supersedes [azure/0015](../azure/0015-ai-gateway.md) (model list and regions).

## Context

The gpt-4.1 models are deprecated and retire on 14 April 2027.

## Decision

The approved models are `gpt-5.6-sol` (2026-07-09) and `text-embedding-3-large`, as regional `Standard` deployments in Australia East only. `gpt-4.1` and `gpt-4.1-mini` come off the GR-13 list.

Both gpt-4.1 models are deprecated, so new customers can't deploy them, and they retire on 14 April 2027. Microsoft's regional Standard table lists `gpt-5.6-sol` in Australia East and has no Australia Southeast column, so the gateway no longer hosts models in Melbourne.

## Consequences

- Losing Melbourne is a known resilience gap: the fallback for a Sydney outage is another cloud's gateway.

Known risk: Microsoft's pages disagree. The availability table (updated 19 October 2026) lists `gpt-5.6-sol` as regional Standard in Australia East, and a footnote on the retirement schedule (updated 16 December 2026) says it isn't offered that way. The owner accepted this, as nothing is deployed yet. If Azure refuses it on the first deploy, change the GR-13 list and the gateway to one of these:

| Fallback | Deployment | Use it for | Retires |
| --- | --- | --- | --- |
| `gpt-5.4` (2026-03-05) | `ProvisionedManaged`, reserved capacity | Real use | 2 September 2027 |
| `gpt-4o` (2024-11-20) | `Standard`, pay as you go; already legacy | A short test only | 14 April 2027 |

## Sources

Read 19 December 2026: [retirement schedule](https://learn.microsoft.com/en-us/azure/foundry/openai/concepts/model-retirement-schedule), [regional availability](https://learn.microsoft.com/en-us/azure/foundry/foundry-models/concepts/models-sold-directly-by-azure-region-availability?pivots=standard).
