# Naming standard

One convention for all three clouds: lowercase, words joined with dashes.

Every app has an app code: exactly four lowercase letters, from its CMDB record, unique and never reused ([decision 0060](../decisions/0060-appcode.md)). The readable name, such as "AML agents", stays on the CMDB record and the team repo description. Short codes keep names inside the tightest cloud limits (24 characters for Azure storage accounts and Key Vaults, 30 for GCP project IDs). The platform's own code is `plat`.

| Code | Values |
| --- | --- |
| App | four lowercase letters, e.g. `amla` |
| Environment | `sbx`, `dev`, `test`, `prod` |
| Region | `syd` (Sydney), `mel` (Melbourne), `sgp` (Singapore) |

| Thing | Pattern | Example |
| --- | --- | --- |
| Team account, subscription or project | `app-env` | `amla-prod` |
| Platform account | `sec-` or `infra-` plus its job | `sec-log-archive` |
| Resource | `app-env-region-type` | `amla-prod-syd-bucket` |
| Team repo | `app`, or the name of a repo the team already has ([decision 0067](../decisions/0067-team-repo-names.md)) | `amla`, `aml-agents` |
| Tenant folder | `tenants/app/cloud/env/region` | `tenants/amla/aws/prod/sydney` |
| Entra group | `cld-app-env-role` | `cld-amla-prod-readonly` |

A bank with many teams can add its business unit code as a prefix, e.g. `fincrime-amla-prod`. `modules/shared/naming` takes it as the optional `business_unit` input.

Region folder names are spelled out (`sydney`, `melbourne`, `singapore`); resource names use the three-letter code.

Where a cloud limits name length (GCP project IDs are 30 characters), the name is cut at a word boundary and a 4-character hash of the full name is added. `modules/shared/naming` does this for every cloud, so nothing builds names by hand.

## Enforcement

`modules/shared/naming`, the request schema in `requests/schemas/`, and the OPA naming rule in `policies/opa/`.

## Exceptions

Exceptions go in the [exceptions register](../../policies/exceptions/README.md): one control, one scope, an owner, platform and security approval, and an expiry within 12 months.
