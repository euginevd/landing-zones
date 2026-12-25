# 0027. Ownership

**Status:** Accepted, 19 December 2026

## Context

Every part of the repo needs a clear owner.

## Decision

Platform team owns platform/ and modules/; security engineering approves policies/ and guardrails; product teams have read access; CODEOWNERS enforces it.

## Rationale

Clear accountability for every part of the repo.

## Implications

- A change to platform/, modules/ or policies/ can't merge without its owner's review.
- Product teams change their tenant only through a request.
