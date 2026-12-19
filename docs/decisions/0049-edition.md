---
status: accepted
date: 2026-12-19
owner: platform team
clouds: aws, azure, gcp
---

# 0049. Terraform edition

## Context

Runs and checks need a home; HCP Terraform costs money and GitHub Actions already runs everything else.

## Decision

Free CLI in GitHub Actions; HCP Terraform as an optional upgrade.

Actions, cloud state and pipeline policy already cover runs and checks; the upgrade adds drift detection and a registry.

## Consequences

- The free CLI runs in GitHub Actions.
- HCP Terraform stays an optional upgrade for drift detection and a private registry.
