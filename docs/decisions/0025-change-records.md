# 0025. Change records

## Context

Banks must keep a change record for every production change.

## Decision

Every prod apply raises a standard change in ServiceNow ([0065](0065-itsm.md)), linked to its pull request.

Banks must keep change records; this keeps them complete with no manual form.

## Consequences

- The pipeline needs a ServiceNow integration before prod applies are switched on.
- Change records are complete without anyone filling in a form.
