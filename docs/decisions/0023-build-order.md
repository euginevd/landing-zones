---
status: accepted
date: 2026-12-19
owner: platform team
clouds: aws, azure, gcp
---

# 0023. Build order

## Context

Gates switched on before the platform works would block the build itself.

## Decision

Code first, workflows disabled; AWS, then Azure, then GCP.

A working platform before gates go on, one cloud at a time to limit risk.

## Consequences

- Workflows, hooks and rulesets are written but off until the owner switches them on.
- AWS is built first, then Azure, then GCP.
