---
status: accepted
date: 2026-12-19
owner: cloud centre of excellence
clouds: aws, azure, gcp
---

# 0003. Clouds

## Context

The bank wants each workload on its best-fit cloud and has to manage concentration risk under APRA CPS 230.

## Decision

AWS, Azure and GCP today.

Avoids lock-in, eases concentration risk under APRA CPS 230, and lets each workload run on its best-fit cloud. Another cloud, such as Oracle Cloud, is a new folder, not a redesign.

## Consequences

- Every shared part (schema, guardrails, vending) is built three times, once per cloud.
- Another cloud, such as Oracle Cloud, is a new folder, not a redesign.
