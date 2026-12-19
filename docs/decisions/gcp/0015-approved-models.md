# 0015. Approved models follow Australian processing

- Status: accepted
- Date: 2026-12-19
- Area: GCP

## Decision

`gemini-3.5-flash` is the only approved model on GCP. `gemini-2.5-pro`, `gemini-2.5-flash` and `text-embedding-005` come off the GR-13 list. Teams that need embeddings use AWS or Azure until Google offers an embedding model processed in Australia.

## Why

Gemini 2.5 Pro and Flash reached their Vertex AI retirement date on 20 October 2026. Of the replacements Google names, its data residency page lists only `gemini-3.5-flash` for machine learning processing in Australia. It lists no Gemini embedding model there, and `text-embedding-005` isn't marked for Australia and retires on 1 April 2027.

Outside the US and EU, Google ties that processing commitment to Single Zone Provisioned Throughput. Buy it before customer data reaches the model; it's a commercial order, not Terraform.

Sources, read 19 December 2026: [model versions](https://docs.cloud.google.com/vertex-ai/generative-ai/docs/learn/model-versions), [data residency](https://docs.cloud.google.com/gemini/platform/resources/data-residency.md.txt).

## Follow-up

Tenants are pinned to a blueprint commit that carries the old list, so they refuse the new model until the pin moves. Once this is on main: bump the gcp pin and `GCP_DEFAULT_MODELS` in `scripts/vend.py`, then regenerate the tenants.
