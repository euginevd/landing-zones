# 0060. App codes and tags

**Status:** Accepted, 19 December 2026

Partly superseded by [0067](0067-team-repo-names.md) (a team can bring a repo with its own name) and [0068](0068-company.md) (a seventh tag, `company`).

## Context

App names like `aml-agents` ran up against cloud name limits: Azure storage accounts and Key Vaults stop at 24 characters and GCP project IDs at 30, before environment and region are added. The request form also asked people to type values the CMDB already holds.

## Decision

Every app has an app code of exactly four lowercase letters, such as `amla`. It comes from the app's CMDB record, is unique and is never reused. The readable name ("AML agents") stays on the CMDB record and goes in the team repo description.

The app code is the key everything hangs off: the CMDB lookup, account and project names (`amla-prod`), the team repo, the tenant folder, the `app-code` tag and cost reports. The platform's own code is `plat`.

The request form is short. The requester picks the app code and enters the workload type, environments and a monthly budget in AUD per environment. Region, recovery region, agents and network appear only when they apply. Cost centre, data class, customer data, criticality, contacts, the owning team and the app owner come read-only from the CMDB record; if the record is incomplete, the field becomes editable and flagged, and the app owner gets a task to fix the record. `x-source` in the request schema records which is which.

Six tags are mandatory, each because it drives a control: `app-code`, `environment`, `owner` (the owning team's group ID, never an email), `cost-centre`, `data-classification` and `criticality`. Keys use dashes and values are lowercase, so the same set works as AWS tags, Azure tags and GCP labels. Anything else about the app (readable name, technical owner, support contact) stays on the CMDB record, found through the app code. The pipeline still stamps `repo` and `commit` for traceability, but they aren't mandatory.

The tags are a guardrail (GR-07). The schema, `modules/shared/naming`, `modules/shared/tags` and the OPA rule refuse a missing tag or a bad app code on every plan. The required-tag policies in each cloud now list the six. The app-code format check in the clouds is built but off, behind `enforce_app_code_tag`: an AWS Config Guard rule, an Azure policy in the GR-07 set and a GCP custom constraint on buckets.

## Alternatives

- Up to 16 characters with dashes: readable, but too long once environment and region are added.
- Two to four letters or digits: more codes available, but letters only is easier to read and say.
- Nine tags, adding `tech-owner`, `support-contact` and `managed-by`: the first drifts from `owner`, the second is on the CMDB record, and drift detection finds unmanaged resources better than a tag.

## Implications

- Names fit every cloud's limits without hashing.
- The three example teams became `amla`, `doca` and `frda`, with their tenant folders and team repos.
- Existing resources tagged `app` or `data-class` need retagging to `app-code` and `data-classification` before the cloud checks are switched on.
- Six tags instead of eight: fewer to keep right, and no two owner tags drifting apart.
- AWS can only detect a bad app tag after the fact, since tag policies can't match a pattern.
- The CMDB has to hold an app code and owner for every app before it can request an account.
