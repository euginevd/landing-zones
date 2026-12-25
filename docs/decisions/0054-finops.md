# 0054. Cost

**Status:** Accepted, 19 December 2026

## Context

Cost needs one view across clouds, split by owner.

## Decision

Apptio Cloudability, with native budgets per account.

## Rationale

One cost view across clouds, split by the mandatory tags.

## Implications

- Cost splits only work if every resource carries the mandatory tags.
- Each account still has a native budget alert.
