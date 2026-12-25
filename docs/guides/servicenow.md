# Connecting ServiceNow

How a "Request a cloud account" form in ServiceNow becomes a pull request here, and how the ticket closes itself when the account exists. The repo side is built; the ServiceNow side is a design for the group's ServiceNow team to build. Nothing here is switched on.

ServiceNow is the group’s service management platform ([decision 0065](../decisions/0065-itsm.md)). For this repo it is optional: anyone can raise the same request by hand as a pull request with a file in `requests/teams/`, and that's how the repo works today.

The whole round trip, as the target state:

<p align="center">
  <img src="../images/vending.svg" alt="Multi-cloud account vending: ServiceNow request and approval, the GitHub pull request with validation, platform approval and provisioning, and the governed environment in one cloud" width="100%">
</p>

## What's built and what isn't

| Step | Who or what | Status |
| --- | --- | --- |
| 1. Form | ServiceNow catalog item | Not built. Build it from the schema (below) |
| 2. Approval | App owner, in ServiceNow | Not built |
| 3. Pull request | ServiceNow flow, through the GitHub spoke | Not built. Today: write the file and open the PR by hand |
| 4. Checks | `vend.yml`: schema, placement recommendation, tenant folders | On. By hand: `scripts/vend.py validate`, `place`, `generate` |
| 5. Review and merge | Platform team | Works today (the main ruleset is on) |
| 6. Apply | `apply.yml`: account, team repo, deploy identity, access, budgets | Built, switched off. Needs the vending GitHub App and cloud credentials |
| 7. Callback | Pipeline to ServiceNow, closes the ticket | Not built |
| 8. Retire | `retire.yml`: closing apply after the hold, then the CMDB callback (`scripts/pipeline/cmdb.py`) | Built, switched off. Needs the retire endpoint below |

The end-to-end flow and who does what is in [docs/spec/delivery.md](../spec/delivery.md).

## 1. The catalog item

One catalog item per request type: "Request a cloud account" (Create), "Change a cloud account" (Modify) and "Close a cloud account" (Decommission). The form is short because the app's CMDB record already knows most of the answers ([decision 0060](../decisions/0060-appcode.md)). The contract is [requests/schemas/request.v1.json](../../requests/schemas/request.v1.json): `x-source` on each field says whether the requester, the CMDB or the platform fills it, and the pipeline refuses any file that doesn't pass it.

### What the requester fills in

| Form field | Request file | Type |
| --- | --- | --- |
| App code | `spec.app` | Pick from the CMDB, searchable by code or name: typing "aml" finds `amla`. Four lowercase letters, unique and never reused. It names the account (`amla-prod`), the `app-code` tag and, unless the team already has a repo, the team repo |
| Workload type | `spec.workloadType` | Drop-down: ai-agent, data-platform, web-app. Picks the blueprint |
| Environments | `spec.environments` | Tick boxes: sbx, dev, test, prod |
| Sandbox expiry | `spec.sandboxExpires` | Shown when sbx is ticked. Date, defaults to 90 days from today and can't be later. Quote it in YAML (`'2027-03-20'`) |
| Monthly budget (AUD) | `spec.budgetMonthlyAud` | One box per environment ticked. AWS budgets are in USD, so vending converts at one fixed rate (`AUD_PER_USD` in `scripts/vend.py`) |

### Shown only when relevant

| Form field | Request file | Shows when |
| --- | --- | --- |
| Region | `spec.regions.primary` | Collapsed, defaults to sydney |
| Recovery region | `spec.regions.recovery` | Criticality is critical or important |
| Agents | `spec.agents` | Workload type is ai-agent |
| AI services | `spec.aiServices` | Workload type is ai-agent, or a web-app with AI ticked |
| AI, PostgreSQL database | `spec.webApp` | Workload type is web-app. AWS only so far |
| Approved destinations | `spec.network.destinations` | Workload type is web-app and "Needs to reach an outside service" is ticked. Sets `internet: approved` |
| Private network, on-premises route | `spec.network` | "Needs private connectivity" is ticked. AWS only so far |
| Existing repo | `spec.repo` | "The team already has a GitHub repo" is ticked. AWS only so far |
| Depends on | `spec.dependsOn` | "Talks to other systems" is ticked |
| Tech stack | `spec.techStack` | Optional, under "More" |

### Close a cloud account

| Form field | Request file | Type |
| --- | --- | --- |
| Environments to retire | `decommission.environments` | Tick boxes from the app's environments. All of them retires the app |
| Close date | `decommission.closeAfter` | Date, once log retention allows. Vending starts the steps 30 days before it |
| Reason | `decommission.reason` | Free text, at least 10 characters |
| Final backup or disposal record | `decommission.finalBackup` | Ticket or record of the last backup, or how the data was disposed of |

Retiring every environment is refused while another app's request still lists this one under `dependsOn`.

### Pulled from the CMDB record, read-only

| Shown as | Request file |
| --- | --- |
| App name | `spec.appName` |
| Company in the group | `spec.company`, the `company` tag |
| Business capability | `spec.businessCapability` |
| Cost centre | `spec.costCentre` |
| Data classification | `spec.dataClass` |
| Holds Australian customer data | `spec.customerData` |
| Criticality | `spec.criticality` |
| Team mailbox, budget alert contacts | `spec.contacts.team`, `.budget` (team mailboxes, never a personal email) |
| Provider notice contacts and phone | `spec.contacts.security`, `.operations`, `.billing`, `.phone`. Optional: security and operations default to the team mailbox, billing to the last budget mailbox, phone to the cloud service desk. Vending sets them as AWS alternate contacts, the Defender for Cloud security contact and GCP Essential Contacts |
| Owning team (group ID, for example `amla-owners`) | `spec.owner`, the `owner` tag |
| App owner, who approves | `metadata.approvedBy` |
| Material service provider, exit plan | `spec.materialProvider`, `spec.exitPlan` (CPS 230: an exit plan is required for critical workloads on a material provider) |

If the record is missing a value, the form shows that field as editable and flagged, the requester fills it in, and the flow raises a task for the app owner to fix the CMDB record. The approval step shows the flag, so nothing unchecked slips through.

### Set by the platform, never on the form

`apiVersion: v1`, `kind`, `metadata.ticket` (the requested item number), `metadata.requestedBy` (the requester's ServiceNow user ID), `metadata.history` and `metadata.attestedOn` (today on a new request, then each time the app owner completes the yearly [attestation](../standards/attestation.md) task). The flow never fills in `placement`; the platform team does that in review. [requests/teams/amla.yaml](../../requests/teams/amla.yaml) shows a finished file.

When the schema changes, bump `apiVersion` and update the form in the same release, so old requests stay valid.

## 2. Approval

The request's flow asks the app owner from the CMDB record to approve before anything reaches GitHub. Add the group's usual extra approvers by data class and criticality (for example security for restricted data, or the risk team for a critical workload on a material provider). A rejected request never becomes a pull request.

## 3. ServiceNow to GitHub

Use ServiceNow's GitHub spoke (IntegrationHub) and a GitHub App, not a personal token:

1. Create a GitHub App owned by the group's GitHub organisation, installed on this repo only, with Contents read and write and Pull requests read and write. Nothing else.
2. Add it as the spoke's connection in ServiceNow, with the App's private key in the credential store.
3. After approval, the flow: renders the request as YAML, creates a branch `request/<ticket>`, commits `requests/teams/<app>.yaml` (or edits the existing file for Modify and Decommission), and opens a pull request titled with the ticket number and app code. Check the spoke's action names in your instance's release.
4. The flow stores the pull request URL on the requested item.

The pull request is then the record. Branch protection still applies: the App can open pull requests but can't merge them, and the platform team reviews every one.

## 4. GitHub back to ServiceNow

After apply, the pipeline tells ServiceNow what was built and closes the ticket. To build it:

1. Create a scripted REST endpoint in ServiceNow that accepts the ticket number, status, cloud, account or subscription or project ID, team repo URL and access group, and closes the requested item when status is success.
2. Give the pipeline an OAuth client for that endpoint only, stored as a GitHub environment secret on the prod environment.
3. Add a final step to `apply.yml` that reads `metadata.ticket` from the merged request file and calls the endpoint once every tenant folder for that app has applied **and verified** (the `verify` step in `apply-root.yml`, below). It posts each folder's verify table to the ticket. On any failure it posts the failed check instead, so the ticket stays open with a reason.

The verify step runs after each tenant apply: a refresh-only plan must show no drift, then `scripts/pipeline/verify-tenant.py` checks the state for the account, subscription or project in its environment's OU, management group or folder; GR-08 attached where the data needs it; a deploy identity that trusts only the team repo's environment; a budget; and the seven mandatory tags matching the request.

When a decommission closes, the daily `retire.yml` runs the closing apply for each folder past its `closeAfter`. Once they all succeed, `scripts/pipeline/cmdb.py` calls a second scripted REST endpoint with the app code, the closed environments, the ticket and whether the whole app is gone. The endpoint records the closed environments on the business application and, when every environment is gone, sets it to Retired and closes the Close a cloud account ticket. Give it its own OAuth client (`SN_RETIRE_TOKEN`) and set its path in `SN_RETIRE_PATH`. Only then does the workflow open a pull request that removes the closed tenant folders and moves a retired app's request to `requests/archive/`.

Production changes raise a standard change in ServiceNow before they apply ([delivery spec](../spec/delivery.md#issues)). Set up a "Landing zone apply" standard change template and an OAuth client limited to the Change Management API (`sn_chg_rest`). The `change` job in `apply-root.yml` raises the change from the plan with the pull request, requested item and run link, waits up to an hour for it to reach Scheduled, and only then lets the prod environment approval and the apply go ahead. A refused or cancelled change stops the apply. Afterwards the change closes as successful or unsuccessful.

## 5. Switching it on

In this order, each through its own issue and the owner's sign-off:

1. Build and test the catalog item and flow against a non-production ServiceNow instance and a fork of this repo.
2. Nothing to do for checks: `vend.yml` is on, so request pull requests are checked and placed automatically.
3. Create the vending GitHub App and cloud credentials, then switch on `apply.yml` ([taking it to production](production.md)).
4. Add the callback step and test it end to end with one real request.

Until then, the platform team runs steps 4, 6 and 7 by hand.
