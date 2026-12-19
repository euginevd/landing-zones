---
type: standard
owner: Cloud Centre of Excellence
status: current
last-reviewed: 2026-12-19
next-review: 2027-12-19
policy: Information Security Policy v3.2
phase: day one
---

# Naming standard

One convention for all three clouds: lowercase, words joined with dashes. App codes up to 16 characters.

| Code | Values |
| --- | --- |
| Environment | `sbx`, `dev`, `test`, `prod` |
| Region | `syd` (Sydney), `mel` (Melbourne), `sgp` (Singapore) |

| Thing | Pattern | Example |
| --- | --- | --- |
| Team account, subscription or project | `app-env` | `aml-agents-prod` |
| Platform account | `sec-` or `infra-` plus its job | `sec-log-archive` |
| Resource | `app-env-region-type` | `aml-agents-prod-syd-bucket` |
| Team repo | `app` | `aml-agents` |
| Tenant folder | `tenants/app/cloud/env/region` | `tenants/aml-agents/aws/prod/sydney` |
| Entra group | `cld-app-env-role` | `cld-aml-agents-prod-readonly` |

A bank with many teams can add its business unit code as a prefix, e.g. `fincrime-aml-agents-prod`. `modules/shared/naming` takes it as the optional `business_unit` input.

Region folder names are spelled out (`sydney`, `melbourne`, `singapore`); resource names use the three-letter code.

Where a cloud limits name length (GCP project IDs are 30 characters), the name is cut at a word boundary and a 4-character hash of the full name is added. `modules/shared/naming` does this for every cloud, so nothing builds names by hand.

## Enforcement

`modules/shared/naming`, the request schema in `requests/schemas/`, and the OPA naming rule in `policies/opa/`.

## Exceptions

Exceptions go in the [exceptions register](../../policies/exceptions/README.md): one control, one scope, an owner, platform and security approval, and an expiry within 12 months.
