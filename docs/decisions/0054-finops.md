---
status: accepted
date: 2026-12-19
owner: finops
clouds: aws, azure, gcp
---

# 0054. Cost

## Context

Cost needs one view across clouds, split by owner.

## Decision

Apptio Cloudability, with native budgets per account.

One cost view across clouds, split by the mandatory tags.

## Consequences

- Cost splits only work if every resource carries the mandatory tags.
- Each account still has a native budget alert.
