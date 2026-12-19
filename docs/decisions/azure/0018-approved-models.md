# 0018. Move to gpt-5.6-sol in Australia East

- Status: accepted
- Date: 2026-12-19
- Area: Azure
- Supersedes: the model list and regions in 0015; the gateway's placement stands

## Decision

The approved models are `gpt-5.6-sol` (2026-07-09) and `text-embedding-3-large`, as regional `Standard` deployments in Australia East only. `gpt-4.1` and `gpt-4.1-mini` come off the GR-13 list.

## Why

Both gpt-4.1 models are deprecated, so new customers can't deploy them, and they retire on 14 April 2027. Microsoft's regional Standard table lists `gpt-5.6-sol` in Australia East and has no Australia Southeast column, so the gateway no longer hosts models in Melbourne. Losing that second region is a known resilience gap: the fallback for a Sydney outage is another cloud's gateway.

Confirm before the first deploy: a footnote on Microsoft's retirement page says `gpt-5.6-sol` isn't offered as Regional Standard, which contradicts its own availability table. If the portal refuses it, use `ProvisionedManaged`, which GR-13 also allows.

Sources, read 19 December 2026: [retirement schedule](https://learn.microsoft.com/en-us/azure/foundry/openai/concepts/model-retirement-schedule), [regional availability](https://learn.microsoft.com/en-us/azure/foundry/foundry-models/concepts/models-sold-directly-by-azure-region-availability?pivots=standard).
