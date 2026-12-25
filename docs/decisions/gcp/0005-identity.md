# 0005. Identity

**Status:** Accepted, 19 December 2026

## Context

GCP needs people from Entra and pipelines without keys.

## Decision

Cloud Identity federated with Entra and provisioned by SCIM; Workload Identity Federation for pipelines.

## Rationale

One identity provider for people, and no keys for machines.

## Implications

- People come from Entra; pipelines hold no service account keys.
