# Connecting ServiceNow

How a "Request a cloud account" form in ServiceNow becomes a pull request here, and how the ticket closes itself when the account exists. The repo side is built; the ServiceNow side is a design for the bank's ServiceNow team to build. Nothing here is switched on.

ServiceNow is optional. Anyone can raise the same request by hand as a pull request with a file in `requests/teams/`, and that's how the repo works today.

## What's built and what isn't

| Step | Who or what | Status |
| --- | --- | --- |
| 1. Form | ServiceNow catalog item | Not built. Build it from the schema (below) |
| 2. Approval | Cost centre owner, in ServiceNow | Not built |
| 3. Pull request | ServiceNow flow, through the GitHub spoke | Not built. Today: write the file and open the PR by hand |
| 4. Checks | `vend.yml`: schema, placement recommendation, tenant folders | Built, switched off. By hand: `scripts/vend.py validate`, `place`, `generate` |
| 5. Review and merge | Platform team | Works today (the main ruleset is on) |
| 6. Apply | `apply.yml`: account, team repo, deploy identity, access, budgets | Built, switched off. Needs the vending GitHub App and cloud credentials |
| 7. Callback | Pipeline to ServiceNow, closes the ticket | Not built |

The end-to-end flow and who does what is in [docs/spec/delivery.md](../spec/delivery.md).

## 1. The catalog item

One catalog item per request type: "Request a cloud account" (Create), "Change a cloud account" (Modify) and "Close a cloud account" (Decommission). Build the form field for field from [requests/schemas/request.v1.json](../../requests/schemas/request.v1.json), which is the contract: the pipeline refuses any file that doesn't pass it.

| Form field | Request file | Type |
| --- | --- | --- |
| App code | `spec.app` | Text, lower case and hyphens; names the account (`app-env`), the team repo and the owner tag |
| Cost centre | `spec.costCentre` | Reference to the cost centre table |
| Workload type | `spec.workloadType` | Choice: ai-agent, data-platform, web-app. Picks the blueprint |
| Data classification | `spec.dataClass` | Choice: public, internal, confidential, restricted |
| Holds Australian customer data | `spec.customerData` | Yes or no |
| Criticality | `spec.criticality` | Choice: critical, important, standard |
| Primary region, recovery region | `spec.regions.primary`, `.recovery` | Choice: sydney, melbourne, singapore |
| Environments | `spec.environments` | Multiple choice, for example dev, prod |
| Monthly budget per environment (AUD) | `spec.budgetMonthlyAud` | One number per environment chosen. Azure and GCP budgets use it as is; AWS budgets are in USD, so vending converts at one fixed rate (`AUD_TO_USD` in `scripts/vend.py`) |
| Team contact, budget contacts | `spec.contacts.team`, `.budget` | Team mailboxes, never a personal email |
| Tech stack, AI services, agents | `spec.techStack`, `spec.aiServices`, `spec.agents` | Optional lists; agents only for ai-agent |
| Depends on | `spec.dependsOn` | Optional rows: system, cloud, volume |
| Material service provider, exit plan | `spec.materialProvider`, `spec.exitPlan` | Exit plan required for critical workloads on a material provider (CPS 230) |
| Private network | `spec.network` | Optional: VPC, on-premises route. AWS only so far |

The flow fills in `apiVersion: v1`, `kind`, and `metadata`: `ticket` (the requested item number), `requestedBy` (the requester's role or ServiceNow user ID) and `approvedBy` (the approver). It never fills in `placement`; the platform team does that in review. [requests/teams/docs-agents.yaml](../../requests/teams/docs-agents.yaml) shows a finished file.

When the schema changes, bump `apiVersion` and update the form in the same release, so old requests stay valid.

## 2. Approval

The request's flow asks the cost centre owner to approve before anything reaches GitHub. Add the bank's usual extra approvers by data class and criticality (for example security for restricted data, or the risk team for a critical workload on a material provider). A rejected request never becomes a pull request.

## 3. ServiceNow to GitHub

Use ServiceNow's GitHub spoke (IntegrationHub) and a GitHub App, not a personal token:

1. Create a GitHub App owned by the bank's GitHub organisation, installed on this repo only, with Contents read and write and Pull requests read and write. Nothing else.
2. Add it as the spoke's connection in ServiceNow, with the App's private key in the credential store.
3. After approval, the flow: renders the request as YAML, creates a branch `request/<ticket>`, commits `requests/teams/<app>.yaml` (or edits the existing file for Modify and Decommission), and opens a pull request titled with the ticket number and app code. Check the spoke's action names in your instance's release.
4. The flow stores the pull request URL on the requested item.

The pull request is then the record. Branch protection still applies: the App can open pull requests but can't merge them, and the platform team reviews every one.

## 4. GitHub back to ServiceNow

After apply, the pipeline tells ServiceNow what was built and closes the ticket. To build it:

1. Create a scripted REST endpoint in ServiceNow that accepts the ticket number, status, cloud, account or subscription or project ID, team repo URL and access group, and closes the requested item when status is success.
2. Give the pipeline an OAuth client for that endpoint only, stored as a GitHub environment secret on the prod environment.
3. Add a final step to `apply.yml` that reads `metadata.ticket` from the merged request file and calls the endpoint once every tenant folder for that app has applied. On failure, it posts the failed step instead, so the ticket stays open with a reason.

Production changes also raise a standard change in ServiceNow, linked to the pull request ([delivery spec](../spec/delivery.md#issues)).

## 5. Switching it on

In this order, each through its own issue and the owner's sign-off:

1. Build and test the catalog item and flow against a non-production ServiceNow instance and a fork of this repo.
2. Switch on `vend.yml`, so request pull requests get checked and placed automatically.
3. Create the vending GitHub App and cloud credentials, then switch on `apply.yml` ([taking it to production](production.md)).
4. Add the callback step and test it end to end with one real request.

Until then, the platform team runs steps 4, 6 and 7 by hand.
