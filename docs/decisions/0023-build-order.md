# 0023. Build order

**Status:** Accepted, 19 December 2026

## Context

Gates switched on before the platform works would block the build itself.

## Decision

Code first, workflows disabled; AWS, then Azure, then GCP.

## Rationale

A working platform before gates go on, one cloud at a time to limit risk.

## Implications

- Workflows, hooks and rulesets are written but off until the owner switches them on.
- AWS is built first, then Azure, then GCP.
