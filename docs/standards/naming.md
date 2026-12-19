---
policy: Information Security Policy v3.2
owner: Cloud Centre of Excellence
reviewed: 2026-12-19
next-review: 2027-12-19
phase: day one
---

# Naming standard

One convention for all three clouds: lowercase, words joined with dashes. Team codes up to 8 characters, app codes up to 16.

| Code | Values |
| --- | --- |
| Environment | `sbx`, `dev`, `test`, `prod` |
| Region | `syd` (Sydney), `mel` (Melbourne), `sgp` (Singapore) |

| Thing | Pattern | Example |
| --- | --- | --- |
| Team account, subscription or project | `team-app-env` | `fincrime-aml-agents-prod` |
| Platform account | `sec-` or `infra-` plus its job | `sec-log-archive` |
| Resource | `team-app-env-region-type` | `fincrime-aml-agents-prod-syd-bucket` |
| Team repo | `team-app` | `fincrime-aml-agents` |
| Tenant folder | `tenants/team/app/cloud/env/region` | `tenants/fincrime/aml-agents/aws/prod/sydney` |
| Entra group | `cld-team-app-env-role` | `cld-fincrime-aml-agents-prod-readonly` |

Region folder names are spelled out (`sydney`, `melbourne`, `singapore`); resource names use the three-letter code.

Where a cloud limits name length (GCP project IDs are 30 characters), the name is cut at a word boundary and a 4-character hash of the full name is added. `modules/shared/naming` does this for every cloud, so nothing builds names by hand.

Enforced by: `modules/shared/naming`, the request schema in `requests/schemas/`, and the OPA naming rule in `policies/opa/`.
