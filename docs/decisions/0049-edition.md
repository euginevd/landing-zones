# 0049. Terraform edition

**Status:** Accepted, 19 December 2026

## Context

Runs and checks need a home; HCP Terraform costs money and GitHub Actions already runs everything else.

## Decision

Free CLI in GitHub Actions; HCP Terraform as an optional upgrade.

## Rationale

Actions, cloud state and pipeline policy already cover runs and checks; the upgrade adds drift detection and a registry.

## Implications

- The free CLI runs in GitHub Actions.
- HCP Terraform stays an optional upgrade for drift detection and a private registry.
