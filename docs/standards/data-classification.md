---
type: standard
owner: Chief Data Office
status: current
last-reviewed: 2026-12-19
next-review: 2027-12-19
policy: Information Security Policy v3.2
phase: day one
---

# Data classification standard

Four classes. Customer data is always `restricted`.

| Class | Examples | Regions | Offshore access | Keys |
| --- | --- | --- | --- | --- |
| `public` | Marketing pages, published rates | Any approved | Yes | Cloud-managed allowed |
| `internal` | Internal docs, non-customer telemetry | Any approved | Yes | Customer-managed |
| `confidential` | Staff data, contracts, unreleased results | Sydney, Melbourne, Singapore | Yes, read-only | Customer-managed |
| `restricted` | Customer data, transaction data, SMRs | Sydney and Melbourne only | No | Bank-held (external key store) |

The class on each request drives:

- Region: `restricted` can't be placed in Singapore (GR-08).
- Placement: the first hard rule in requests/placement/.
- Offshore access: engineers in Bengaluru get no role in accounts tagged `restricted` and `prod`.
- Keys: see keys-and-secrets.md.

## Enforcement

the request schema, the placement policy, GR-08 in each cloud and the `data-class` tag.

## Exceptions

Exceptions go in the [exceptions register](../../policies/exceptions/README.md): one control, one scope, an owner, platform and security approval, and an expiry within 12 months.
