---
status: accepted
date: 2026-12-19
owner: platform team
clouds: aws, azure, gcp
---

# 0026. Deploy target

## Context

The repo is a public reference, and nobody should need cloud accounts to test it.

## Decision

Code only: validated and tested with mocked providers, never applied to a real cloud.

A public reference anyone can clone and test for free; a bank adds its own backends and credentials to deploy.

## Consequences

- Everything is validated and tested with mocked providers, never applied.
- A bank adds its own backends and credentials to deploy it.
