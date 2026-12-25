# Tagging standard

Seven tags are mandatory on every resource ([0060](../decisions/0060-appcode.md), [0068](../decisions/0068-company.md)). Each one drives a control on its own. The requester picks the app code and environments on the form; the rest come from the app's CMDB record.

| Tag | Comes from | Allowed values | Example | What it drives |
| --- | --- | --- | --- | --- |
| `app-code` | Form, picked from the CMDB | exactly four lowercase letters | `amla` | Join key to the CMDB, names and cost reports |
| `environment` | Form | `sbx`, `dev`, `test`, `prod` | `prod` | Policies that differ between prod and non-prod |
| `owner` | CMDB | the owning team's group ID, never an email | `amla-owners` | Who gets paged and who's accountable |
| `company` | CMDB | `bank`, `travel`, `health`; `group` for group-wide apps and the platform's own resources | `bank` | Whose identities reach Restricted data, key areas and spend per company |
| `cost-centre` | CMDB | `cc-` and 4 digits | `cc-4521` | Chargeback and budgets |
| `data-classification` | CMDB | `public`, `internal`, `confidential`, `restricted` | `restricted` | Encryption, DLP and placement rules |
| `criticality` | CMDB | `critical`, `important`, `standard` | `critical` | Backup and DR policy |

The pipeline also stamps `repo` and `commit` on everything it deploys, so every resource maps back to its code and IaC adoption can be measured ([iac.md](iac.md)). They aren't mandatory and no guardrail checks them. Anything else about the app, such as its readable name or support contact, stays on the CMDB record and is found through the app code.

A temporary resource also carries `expiry`, the last day it's needed (`YYYY-MM-DD`). Once that day has passed, every plan that still keeps the resource fails with GR-07 until it's removed or given a later date. Sandbox accounts have their own date on the request ([environments](environments.md)).

Keys are lowercase with dashes in every cloud, so the same keys work as AWS tags, Azure tags and GCP labels. GCP label values can't hold every character a tag can, so values are kept to lowercase letters, digits and dashes everywhere.

Backup tags are separate and optional: `backup` = `tier-critical`, `tier-important` or `tier-standard` opts a resource into the matching backup plan (see backup.md).

VPCs also carry `segment` (`prod` or `nonprod`). It picks their Cloud WAN segment, and the IPAM pools refuse a VPC without it.

## Enforcement

- AWS: tag policy (management policy) plus `default_tags` in every provider block.
- Azure: the require-tags policy assignment at the `reef` management group.
- GCP: labels checked by the OPA rule in `policies/tagging/` on every plan.
- Everywhere: `modules/shared/tags` builds the map, and `policies/tagging/` holds the rule as code.

The `app-code` value must be a four-letter app code ([decision 0060](../decisions/0060-appcode.md)). `modules/shared/tags` and the OPA rule check it on every plan. In the clouds the check is built but off until the platform owner sets `enforce_app_code_tag` in each `40-security` layer:

- AWS: an AWS Config Guard rule (`policies/guardrails/aws/app-code.guard`). Detective only, because tag policies can't match a pattern.
- Azure: `GR-07-app-code.json`, added to the GR-07 set on resource groups; resources inherit the tag.
- GCP: the `lzBucketAppCodeLabel` custom constraint on buckets. Like every custom constraint, it also runs in dry-run on Transitional.

The plan check and the clouds' own required-tag policies refuse a resource with any of the seven missing.

## Exceptions

Exceptions go in the [exceptions register](../../policies/exceptions/README.md): one control, one scope, an owner, platform and security approval, and an expiry within 12 months.
