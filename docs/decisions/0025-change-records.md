---
status: accepted
date: 2026-12-19
owner: platform team
clouds: aws, azure, gcp
---

# 0025. Change records

## Context

Banks must keep a change record for every production change.

## Decision

Every prod apply raises a standard change in ServiceNow, linked to its pull request.

Banks must keep change records; this keeps them complete with no manual form.

## Consequences

- The pipeline needs a ServiceNow integration before prod applies are switched on.
- Change records are complete without anyone filling in a form.
