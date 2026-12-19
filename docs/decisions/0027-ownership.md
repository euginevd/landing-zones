---
status: accepted
date: 2026-12-19
owner: platform team
clouds: aws, azure, gcp
---

# 0027. Ownership

## Context

Every part of the repo needs a clear owner.

## Decision

Platform team owns platform/ and modules/; security engineering approves policies/ and guardrails; product teams have read access; CODEOWNERS enforces it.

Clear accountability for every part of the repo.

## Consequences

- A change to platform/, modules/ or policies/ can't merge without its owner's review.
- Product teams change their tenant only through a request.
