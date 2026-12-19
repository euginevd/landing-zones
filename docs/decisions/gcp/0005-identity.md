---
status: accepted
date: 2026-12-19
owner: identity team
clouds: gcp
---

# 0005. Identity

## Context

GCP needs people from Entra and pipelines without keys.

## Decision

Cloud Identity federated with Entra and provisioned by SCIM; Workload Identity Federation for pipelines.

One identity provider for people, and no keys for machines.

## Consequences

- People come from Entra; pipelines hold no service account keys.
