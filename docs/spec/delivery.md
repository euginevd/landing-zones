# Delivery spec

How a request becomes a vended account, how changes reach the repo, and the guardrails along the way. The why is in [intent.md](../intent.md); the decisions behind it are 0017 to 0026 in the [decision records](../decisions/README.md).

## Requests

Teams ask for what they need, not for a cloud. The platform team recommends where it lands, based on company policy and cloud agreements.

In this repo, ServiceNow is optional. The request file format and the placement policy live here, so a request can also be raised by hand as a pull request. How to build the ServiceNow side, and what's built today, is in [Connecting ServiceNow](../guides/servicenow.md).

## Request types

Three types cover the life of an account, subscription or GCP project:

| Type | What it does |
| --- | --- |
| Create | New account for a team or project, placed in the recommended cloud |
| Modify | Changes to an existing one: network access, budget, people’s access, a new environment such as prod |
| Decommission | Moves it to a suspended area, keeps logs for the retention period, then closes it |

In ServiceNow, each type is a catalog item (for example “Request a cloud account”) raised as a service request. A JSON schema in requests/schemas is the contract: the ServiceNow form is built from it field for field, every request file must pass it, and each file carries a version (apiVersion: v1) so the format can change without breaking old requests. ServiceNow reaches GitHub through its GitHub spoke, signed in as a GitHub App with access to this repo only, and GitHub calls back to ServiceNow with a webhook when the pipeline finishes.

## Workflow

<p align="center">
  <img src="../images/vending.svg" alt="Multi-cloud account vending: ServiceNow request and approval, the GitHub pull request with validation, platform approval and provisioning, and the governed environment in one cloud" width="100%">
</p>

End to end for a Create request, from a product owner asking to a team building in its new account.

| Step | Who | What happens | What gets created |
| --- | --- | --- | --- |
| 1 | Product owner | Opens the ServiceNow Service Portal, picks “Request a cloud account” and fills in team, project, cost centre, workload type, data sensitivity, region, environments and budget | Service request and requested item |
| 2 | App owner, plus security or risk when the data class or criticality needs it | Approves the request in ServiceNow | Approval record |
| 3 | ServiceNow flow | Writes the request as a file on a new branch and opens a pull request linked to the ticket | requests/teams/app.yaml and a pull request |
| 4 | Pipeline | Checks the file against the schema, runs the placement policy and comments the recommended cloud and the Terraform plan | Pull request comment |
| 5 | Platform team | Reviews the recommendation, keeps or overrides the cloud, approves and merges | Merged request file |
| 6 | Pipeline | Generates the tenant folder from the chosen blueprint and applies it | tenants/app/cloud/env/, the new account, subscription or GCP project, the team’s GitHub repo and roles (see Vending) |
| 7 | Pipeline | Verifies each tenant folder (no drift, right OU or folder, guardrails, deploy trust, budget, tags), posts the result to the ticket, and closes it only when every folder applied and verified. A failed check leaves it open with the reason | Verify report, updated or closed ticket |
| 8 | Product owner’s team | Gets read-only console access through single sign-on, and builds the workload through pull requests in its own vended repo | Workload code in the team’s repo |

Modify follows the same path with an edit to the existing request file. Decommission edits it to mark the account for closure. Until the workflows are switched on, the platform team runs steps 4, 6 and 7 by hand.

## Vending

*Vending means a team gets a ready-made, pre-secured account automatically, a bit like a vending machine.*

No click ops, meaning no changes made by hand in the cloud console. Everything a team runs in the cloud goes through a GitHub workflow, so vending hands over more than an empty account:

- The account, subscription or GCP project, placed in the right OU, management group or folder.
- A GitHub repo for the team, created from a starter template, with the team given write access.
- A deploy role that trusts only that repo, through OIDC. It’s the only identity that can change anything.
- Read-only console access for the team’s people, through single sign-on.
- A guardrail that blocks writes from anyone but the deploy role and a logged, alarmed break-glass role.
- Required tags on every resource (the seven in the [tagging standard](../standards/tagging.md)), so anything in the cloud maps back to its code and anything untagged shows up as click ops.

Sandbox accounts are the one place people can click freely.

Network is picked on the request form: whether the team needs a VPC, and whether it connects to on-premises. Vending builds it private, from the IP plan, and attaches it to the hub. It’s off unless asked for, and it starts with AWS. There’s no open internet access: a web app can ask for named destinations, such as Microsoft sign-in, and nothing else ([aws/0033](../decisions/aws/0033-approved-egress.md)).

## Issues

Every change to this repo starts from a GitHub issue, so each change traces back to a reason. The only exception is the first skeleton commit, since issues need the repo to exist.

- Build work: one issue per build step, with its “done when” as the checklist. An engineer or agent works on a branch, and the pull request says “Closes #n”, often for several issues at once. A person reviews and merges, and the issue closes itself.
- Vend requests: no issue. The pull request from ServiceNow, carrying the ticket number, is the record, and the pipeline does every step after merge. An issue is raised only for hands-on follow-up the pipeline can’t do yet.
- Production changes: every apply to a production root (a platform layer or a `prod` tenant folder) raises a standard change in ServiceNow from its plan, linked to the pull request and the requested item. The order is plan, change authorised, prod environment approval, apply; the change closes with the apply's result. `scripts/pipeline/change.py` does the ServiceNow side and the `change` job in `apply-root.yml` gates the apply, so the group’s change records stay complete without a manual change form.

An issue is always required before:

- Changing platform/, modules/ or policies/, since those affect every team.
- Changing a standard in docs/standards/ or the intent.
- Adding or extending an exception.
- Switching a workflow on, or changing anything in prod outside a vend request.
- Decommissioning anything outside a Decommission request.

Small fixes, such as a typo in a doc, can go straight to a pull request. Issue templates cover build step, change, bug and exception.

## AI SDLC guardrails

*AI SDLC is the software development life cycle with AI coding agents doing much of the work, under human review.*

Every engineer works with an approved AI coding agent ([tooling spec](tooling.md)), so the repo is built for many people and many agents at once.

- One shared AGENTS.md, plus shared skills and prompts in the repo, so every agent follows the same rules.
- Agents run under their own GitHub identity, separate from the engineer who started them, so every change shows who and what made it.
- Agents work on branches and open pull requests. After the bootstrap build, a human reviews and merges; agents never apply to production directly.
- Small leaf folders and one state per folder let many agents work in parallel without stepping on each other.
- Docs next to the code give agents the context they need; lessons learned go back into docs/lessons.md.

Guardrails run end to end, from the engineer’s laptop to the running agent, using the same tools as the sdlc-template, built fresh for this repo. The same scans run at more than one stage on purpose: a hook can be skipped, a required check can’t. All of it was built switched off, so nothing slowed the first build down. The checks and scans now run on every pull request. The hooks, and the workflows that plan and apply, are still off. Each guardrail is switched on only when the owner says so ([switch-on runbook](../runbooks/switch-on-guardrails.md)). DAST and image signing don’t apply, since the repo builds no app or images.

| Stage | Guardrails | Tools |
| --- | --- | --- |
| Developer endpoint | Managed laptop with EDR; approved coding agents with central settings; deny rules for force-push, --no-verify, terraform apply and destroy, and reading .tfvars or .env; an edit guard and a Stop hook that runs the quick checks | Cortex XDR, Claude Code settings and hooks, GitHub Copilot policies |
| Git hooks | Before every push: secrets, vulnerable packages and IaC misconfigurations; terraform fmt and validate; tflint; no AI attribution in commits | lefthook, Gitleaks, Trivy, tflint |
| Repo | Protected main, squash-only, required checks, one approval from someone other than the author, CODEOWNERS; push protection; Dependabot | GitHub rulesets, GitHub Advanced Security |
| Workflows | IaC and policy scans, OPA and Checkov policy tests, SAST, workflow linting, actions pinned by commit, read-only default token, OIDC only, SBOM and signed provenance; cost estimate on every plan | Checkov, Trivy, tflint, OPA, Semgrep, CodeQL, zizmor, actionlint, Infracost |
| Cloud | Guardrails GR-01 to GR-14; only the pipeline writes; native security services and the CNAPP on top | Organization policies, Azure Policy, SCPs and RCPs, Wiz |
| Runtime | Agent identity per agent, model allow-lists, prompt and response filtering, AI gateway limits, logging to the SIEM, EDR on hosts | Bedrock Guardrails, Azure AI Content Safety, Model Armor, Sentinel, Cortex XDR |

The agent works, a control checks, a person decides. The agent never deploys or approves its own work.

## Brownfield intake

*Brownfield means cloud accounts that already exist before the landing zone; greenfield means starting fresh.*

The landing zone is built greenfield, but the group’s existing estate is large and comes in over time through a transitional area in each cloud: a Transitional OU on AWS, a Transitional management group on Azure and a Transitional folder on GCP. Azure and GCP have no official name for this, so the AWS term is used everywhere.

- Inventory first: discover what’s in each existing account, then import what’s staying into Terraform with import blocks.
- Staged guardrails: audit or dry-run mode on transitional accounts, deny once they’re fixed. New guardrails are tried in a policy staging area before rollout.
- Exceptions: a register in policies/exceptions/, each entry with an owner and an expiry date.
- Migration waves: accounts move in batches, each tracked in requests/migrations/ with its status.
- IP address plan: existing ranges are mapped so the new hubs don’t overlap them (see docs/spec/network.md).
- Logging first: transitional accounts send logs to the central logging area from day one.
- Access clean-up: long-lived keys and local users are removed before an account leaves Transitional.

How IaC adoption is measured, its stages and its targets are in the [IaC standard](../standards/iac.md).

## Testing

- terraform fmt, validate and tflint in every folder.
- terraform test files for every module, with mocked providers so they run without cloud access.
- Policy tests: OPA and Checkov rules run against sample plans, including a deliberately insecure one that must fail.
- Runs locally through lefthook from day one, and on every pull request once the workflows are on.
