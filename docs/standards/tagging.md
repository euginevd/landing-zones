---
type: standard
owner: Cloud Centre of Excellence
status: current
last-reviewed: 2026-12-19
next-review: 2027-12-19
policy: Information Security Policy v3.2
phase: day one
---

# Tagging standard

Eight tags are mandatory on every resource. Six come from the request, and two are stamped by the pipeline so every resource maps back to its code. Anything without them shows up as click ops.

| Tag | Set by | Allowed values | Example |
| --- | --- | --- | --- |
| `app` | Request, the ServiceNow application ID | 2 to 16 lowercase characters and dashes | `aml-agents` |
| `owner` | Request | app code, up to 16 characters | `aml-agents` |
| `cost-centre` | Request | `cc-` and 4 digits | `cc-4521` |
| `environment` | Vending | `sbx`, `dev`, `test`, `prod` | `prod` |
| `data-class` | Request | `public`, `internal`, `confidential`, `restricted` | `restricted` |
| `criticality` | Request | `critical`, `important`, `standard` | `critical` |
| `repo` | Pipeline, automatic | the repo name | `aml-agents` |
| `commit` | Pipeline, automatic | a 40-character Git SHA | |

Phase two adds `expiry` (a date, `YYYY-MM-DD`) for temporary resources.

Keys are lowercase with dashes in every cloud, so the same keys work as AWS tags, Azure tags and GCP labels. GCP label values can't hold every character a tag can, so values are kept to lowercase letters, digits and dashes everywhere.

Backup tags are separate and optional: `backup` = `tier-critical`, `tier-important` or `tier-standard` opts a resource into the matching backup plan (see backup.md).

VPCs also carry `segment` (`prod` or `nonprod`). It picks their Cloud WAN segment, and the IPAM pools refuse a VPC without it.

## Enforcement

- AWS: tag policy (management policy) plus `default_tags` in every provider block.
- Azure: the require-tags policy assignment at the `bank` management group.
- GCP: labels checked by the OPA rule in `policies/tagging/` on every plan.
- Everywhere: `modules/shared/tags` builds the map, and `policies/tagging/` holds the rule as code.

## Exceptions

Exceptions go in the [exceptions register](../../policies/exceptions/README.md): one control, one scope, an owner, platform and security approval, and an expiry within 12 months.
