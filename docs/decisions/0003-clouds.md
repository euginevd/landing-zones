# 0003. Clouds

**Status:** Accepted, 19 December 2026

## Context

The group wants each workload on its best-fit cloud and has to manage concentration risk under APRA CPS 230.

## Decision

AWS, Azure and GCP today.

## Rationale

Avoids lock-in, eases concentration risk under APRA CPS 230, and lets each workload run on its best-fit cloud. Another cloud, such as Oracle Cloud, is a new folder, not a redesign.

## Implications

- Every shared part (schema, guardrails, vending) is built three times, once per cloud.
- Another cloud, such as Oracle Cloud, is a new folder, not a redesign.
