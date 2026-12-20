# Ownership attestation standard

Every vended AWS account, Azure subscription and Google Cloud project is confirmed by its app owner once a year: still needed, still owned by the same team, and still classified correctly. It applies to every request in `requests/teams/`. People's access is reviewed separately, each quarter, in SailPoint; this standard covers the accounts themselves.

## Requirements

- Each request records `metadata.attestedOn`, the date the app owner (`metadata.approvedBy`) last confirmed it. A request with no date counts as overdue.
- The owner is asked 30 days before the year is up, through a ServiceNow task on the app's CMDB record.
- The owner answers one of three ways:
  - **Yes, unchanged**: ServiceNow sets `attestedOn` to today through a Modify request.
  - **Yes, with changes**: the same Modify request also corrects the owner, cost centre, data classification or criticality.
  - **No longer needed**: ServiceNow raises a Decommission request for the app.
- No answer within 30 days of the due date escalates to the cost centre owner, and the app shows as `escalate` until it's answered.
- An app the CMDB lists as retired, or doesn't list at all, is orphaned. Orphaned apps go to the platform team to find an owner or decommission within 30 days.

## Enforcement

- `scripts/check-attestation.py` lists apps that are due, overdue, escalated or orphaned, from the request files and a CMDB export (`--cmdb`).
- The monthly `attestation` workflow (off until switched on) runs it and keeps one open issue with the list, for the platform team and the ServiceNow integration to act on.
- `metadata.attestedOn` is in the request schema; vending ignores it, so an attestation never changes a tenant folder.

## Exceptions

Exceptions go in the [exceptions register](../../policies/exceptions/README.md): one control, one scope, an owner, platform and security approval, and an expiry within 12 months.
