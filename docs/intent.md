# landing-zones: intent


*Typically a private repo; shown here as public for sharing purposes, with fictional names, policies and data.*

landing-zones is a public Terraform repo for a fictional Australian bank’s landing zones across AWS, Azure and GCP, in Sydney, Melbourne and Singapore. Teams ask for what they need through ServiceNow, and vending gives them an account, their own repo, a deploy role and read-only console access, so nothing gets built by hand. Workloads are built to move: an app on AWS today can move to Azure or GCP later with planned rework rather than a rewrite (see 1.15). Engineers and their AI agents work from the same repo, where standards and code sit side by side.

*A landing zone is the pre-built, secured cloud foundation (accounts, identity, network, logging and guardrails) that every workload lands on.*

*Diagram: One repo runs the bank's landing zones across three clouds (The big picture · people, repo, pipeline, three clouds)*

Agents never edit the intent, but otherwise have full autonomy to build, test and deploy from it. Changes to the intent come only through a pull request that CODEOWNERS makes me approve.

This doc is the written version of the repo: agents build the code from it (spec-driven development). Each part lands in the repo like this:

| In this doc | In the repo |
| --- | --- |
| Overview tab | docs/intent.md |
| Decisions tab | docs/decisions/, one record per decision, with a subfolder per cloud and an index |
| Identity, Network, Tooling, AWS, Azure and GCP tabs | docs/spec/identity.md, network.md, tooling.md, aws.md, azure.md and gcp.md |
| Standards in 1.10, and docs/standards/guardrails.md | docs/standards/, one file each |
| Each “Done when” | A GitHub issue |

Until the first commit, this doc is the backbone. After that, the docs in the repo are the source of truth and change only by pull request, so the two never drift.

## 1. Scenario

A fictional Australian bank is setting up a greenfield landing zone across AWS, Azure and GCP, in three regions, run by a team of 20 engineers working alongside AI agents. Its existing accounts and workloads sit in a transitional area and get migrated in later (see 1.9).

The first app built on this landing zone is the anti-money laundering (AML) agents from the [ai-security-fixes use case](https://claude.ai/artifact/LC9UoUj1XiQ6bkfEmcb5Vd#be6207a5-98ae): agents that triage transaction monitoring alerts and draft suspicious matter reports (SMRs), with an analyst making every decision. It comes in as a Create request like any other team and gets its own vended account and repo; the app’s code lives in that repo, not this one. The landing zone gives it private model access, short-lived credentials and full logging.

It has to scale across clouds, teams and projects. Adding a team or project should be a config entry that vends its own account, subscription or GCP project, not new code. Each team gets its own tenant folder and state here, and its own repo for workloads, so teams can’t touch each other’s stacks.

### 1.1 Requests

Teams ask for what they need, not for a cloud. The platform team recommends where it lands, based on company policy and cloud agreements.

In this repo, ServiceNow is optional. The request file format and the placement policy live here, so a request can also be raised by hand as a pull request.

### 1.2 Request types

Three types cover the life of an account, subscription or GCP project:

| Type | What it does |
| --- | --- |
| Create | New account for a team or project, placed in the recommended cloud |
| Modify | Changes to an existing one: network access, budget, people’s access, a new environment such as prod |
| Decommission | Moves it to a suspended area, keeps logs for the retention period, then closes it |

In ServiceNow, each type is a catalog item (for example “Request a cloud account”) raised as a service request. A JSON schema in requests/schemas is the contract: the ServiceNow form is built from it field for field, every request file must pass it, and each file carries a version (apiVersion: v1) so the format can change without breaking old requests. ServiceNow reaches GitHub through its GitHub spoke, signed in as a GitHub App with access to this repo only, and GitHub calls back to ServiceNow with a webhook when the pipeline finishes.

### 1.3 Workflow

End to end for a Create request, from a product owner asking to a team building in its new account.

| Step | Who | What happens | What gets created |
| --- | --- | --- | --- |
| 1 | Product owner | Opens the ServiceNow Service Portal, picks “Request a cloud account” and fills in team, project, cost centre, workload type, data sensitivity, region, environments and budget | Service request and requested item |
| 2 | Cost centre owner | Approves the request in ServiceNow | Approval record |
| 3 | ServiceNow flow | Writes the request as a file on a new branch and opens a pull request linked to the ticket | requests/teams/app.yaml and a pull request |
| 4 | Pipeline | Checks the file against the schema, runs the placement policy and comments the recommended cloud and the Terraform plan | Pull request comment |
| 5 | Platform team | Reviews the recommendation, keeps or overrides the cloud, approves and merges | Merged request file |
| 6 | Pipeline | Generates the tenant folder from the chosen blueprint and applies it | tenants/app/cloud/env/, the new account, subscription or GCP project, the team’s GitHub repo and roles (see 1.4) |
| 7 | Pipeline | Calls back to ServiceNow with the account ID and access group, and closes the ticket | Updated, closed ticket |
| 8 | Product owner’s team | Gets read-only console access through single sign-on, and builds the workload through pull requests in its own vended repo | Workload code in the team’s repo |

*Diagram: One request file becomes an account, a repo and its guardrails (Vending flow · 5 steps to a ready account)*

Modify follows the same path with an edit to the existing request file. Decommission edits it to mark the account for closure. Until the workflows are switched on, the platform team runs steps 4, 6 and 7 by hand.

### 1.4 Vending

*Vending means a team gets a ready-made, pre-secured account automatically, a bit like a vending machine.*

No click ops, meaning no changes made by hand in the cloud console. Everything a team runs in the cloud goes through a GitHub workflow, so vending hands over more than an empty account:

- The account, subscription or GCP project, placed in the right OU, management group or folder.
- A GitHub repo for the team, created from a starter template, with the team given write access.
- A deploy role that trusts only that repo, through OIDC. It’s the only identity that can change anything.
- Read-only console access for the team’s people, through single sign-on.
- A guardrail that blocks writes from anyone but the deploy role and a logged, alarmed break-glass role.
- Required tags on every resource (the eight in 1.14), so anything in the cloud maps back to its code and anything untagged shows up as click ops.

Sandbox accounts are the one place people can click freely.

Network is picked on the request form: whether the team needs a VPC, and whether it connects to on-premises. Vending builds it private, from the IP plan, and attaches it to the hub. It’s off unless asked for, it starts with AWS, and internet access isn’t offered yet.

### 1.5 Regions

| Region | Role | Data |
| --- | --- | --- |
| Sydney | Primary | Customer data allowed |
| Melbourne | Disaster recovery; critical apps can run active-active | Customer data allowed |
| Singapore | Asia expansion and non-customer workloads | No Australian customer data |

- Every workload spans at least two availability zones; critical ones span three.
- Region is a field on every request, and policy limits customer data to the Australian regions.
- A new region is a config entry in the platform layers, not new code.

### 1.6 Teams

About 20 engineers: roughly 80% in Australia and 20% in Bengaluru, India, across time zones.

- Platform engineers build and own the landing zone code.
- Site reliability engineers (SREs) run it and handle incidents.
- CloudOps handle day-to-day changes, access and cost.
- Security engineering and SecOps review guardrails and watch for threats.
- Offshore engineers work on all code but have no access to production customer data.

### 1.7 Source of truth

The repo is the single source of truth: standards and code sit side by side, so a rule and the code that enforces it change in the same pull request. It holds tagging standards, backup policies, guardrails applied the same way across all three clouds, and runbooks.

| Who | Repo access |
| --- | --- |
| Platform engineers | Write through pull requests, approve platform/ and modules/ |
| SREs and CloudOps | Write through pull requests, approve runbooks and ops changes |
| Security engineering | Read, and required approver on policies/ and guardrails |
| SecOps | Read |
| Auditors and risk | Read |
| Product teams | Read; they work in their own vended repos |
| AI agents | Open pull requests on branches, never merge, never edit intent.md |

### 1.8 AI SDLC

*AI SDLC is the software development life cycle with AI coding agents doing much of the work, under human review.*

Every engineer works with an approved AI coding agent (see docs/spec/tooling.md), so the repo is built for many people and many agents at once.

- One shared AGENTS.md, plus shared skills and prompts in the repo, so every agent follows the same rules.
- Agents run under their own GitHub identity, separate from the engineer who started them, so every change shows who and what made it.
- Agents work on branches and open pull requests. After the bootstrap build, a human reviews and merges; agents never apply to production directly.
- Small leaf folders and one state per folder let many agents work in parallel without stepping on each other.
- Docs next to the code give agents the context they need; lessons learned go back into docs/lessons.md.

Guardrails run end to end, from the engineer’s laptop to the running agent, using the same tools as the sdlc-template, built fresh for this repo. The same scans run at more than one stage on purpose: a hook can be skipped, a required check can’t. The build puts all of it in place but leaves it switched off, so nothing slows the first build down: hooks are installed but not active, workflows are committed as .disabled, and rulesets and scans are written but not applied. During the build, only terraform validate and the tests with mocked providers run. Each guardrail is switched on only when the owner says so (4.2). DAST and image signing don’t apply, since the repo builds no app or images.

| Stage | Guardrails | Tools |
| --- | --- | --- |
| Developer endpoint | Managed laptop with EDR; approved coding agents with central settings; deny rules for force-push, --no-verify, terraform apply and destroy, and reading .tfvars or .env; an edit guard and a Stop hook that runs the quick checks | Cortex XDR, Claude Code settings and hooks, GitHub Copilot policies |
| Git hooks | Before every push: secrets, vulnerable packages and IaC misconfigurations; terraform fmt and validate; tflint; no AI attribution in commits | lefthook, Gitleaks, Trivy, tflint |
| Repo | Protected main, squash-only, required checks, one approval from someone other than the author, CODEOWNERS; push protection; Dependabot | GitHub rulesets, GitHub Advanced Security |
| Workflows | IaC and policy scans, OPA and Checkov policy tests, SAST, workflow linting, actions pinned by commit, read-only default token, OIDC only, SBOM and signed provenance; cost estimate on every plan | Checkov, Trivy, tflint, OPA, Semgrep, CodeQL, zizmor, actionlint, Infracost |
| Cloud | Guardrails GR-01 to GR-14; only the pipeline writes; native security services and the CNAPP on top | Organization policies, Azure Policy, SCPs and RCPs, Wiz |
| Runtime | Agent identity per agent, model allow-lists, prompt and response filtering, AI gateway limits, logging to the SIEM, EDR on hosts | Bedrock Guardrails, Azure AI Content Safety, Model Armor, Sentinel, Cortex XDR |

The agent works, a control checks, a person decides. The agent never deploys or approves its own work.

*Diagram: Agents write and propose; people approve; only the pipeline deploys (AI SDLC loop · issue to deploy)*

### 1.9 Brownfield

*Brownfield means cloud accounts that already exist before the landing zone; greenfield means starting fresh.*

The landing zone is built greenfield, but the bank’s existing estate is large and comes in over time through a transitional area in each cloud: a Transitional OU on AWS, a Transitional management group on Azure and a Transitional folder on GCP. Azure and GCP have no official name for this, so the AWS term is used everywhere.

- Inventory first: discover what’s in each existing account, then import what’s staying into Terraform with import blocks.
- Staged guardrails: audit or dry-run mode on transitional accounts, deny once they’re fixed. New guardrails are tried in a policy staging area before rollout.
- Exceptions: a register in policies/exceptions/, each entry with an owner and an expiry date.
- Migration waves: accounts move in batches, each tracked in requests/migrations/ with its status.
- IP address plan: existing ranges are mapped so the new hubs don’t overlap them (see docs/spec/network.md).
- Logging first: transitional accounts send logs to the central logging area from day one.
- Access clean-up: long-lived keys and local users are removed before an account leaves Transitional.

IaC adoption is how much of the estate is managed as code, measured as the share of resources carrying the pipeline’s repo and commit tags. New accounts start at 100%, since people can’t write outside Sandbox. Brownfield accounts get there in stages:

1. Discover: Wiz and each cloud’s inventory list every resource; anything without repo and commit tags counts as unmanaged.
2. Decide: each resource is imported, replaced by a vended equivalent, or retired, recorded against its migration wave.
3. Import: Terraform import blocks with generated config bring kept resources under code, into the account’s tenant folder.
4. Lock down: once an account reaches 95% adoption, people move from read-write to read-only, and only the pipeline and break-glass can write; it then leaves Transitional.
5. Hold: weekly drift detection plans every folder, and any change made outside the pipeline raises a finding.

Adoption per account is reported monthly, with the brownfield target and dates in docs/standards/iac.md.

### 1.10 Standards

The bank’s cloud standards live in the repo as markdown in docs/standards/, with the enforced version of each in policies/. AGENTS.md tells every agent to read them before changing anything, so anyone who clones the repo and starts an agent gets the enterprise rules with it.

Documents follow the usual policy, standard, procedure split:

- Policies, such as the information security policy, are owned by governance, risk and compliance (GRC), approved by executives and kept in the GRC system. Policies are published to all staff, so a read-only copy sits in docs/policies/ for every engineer and agent to read.
- Standards that put a policy into practice in the cloud, such as naming, tagging and backup, live in docs/standards/: versioned, changed by reviewed pull request and read by agents.
- Procedures live in docs/runbooks/.

Policies change through the year, not just at annual review. Each standard records the policy version it follows and a review date. When GRC updates a policy, an issue is raised in the repo (automatically from ServiceNow GRC, or by hand), and one pull request updates the policy copy, the standard and the guardrail code together. New rules go out in audit mode first, then switch to deny.

*Diagram: A policy change flows down to code in one pull request (Policy to code · three tiers and their owners)*

| Standard | Covers | File |
| --- | --- | --- |
| Compliance | Control mapping to APRA CPS 234 and CPS 230, the Privacy Act 1988, the Essential Eight, CIS benchmarks and the ISM | compliance.md |
| Environments | What each of sandbox, dev, test and prod allows | environments.md |
| Identity | Identity provider, groups and who gets what access | identity.md |
| Naming | Names for accounts, resources, repos and folders (see 1.14) | naming.md |
| Tagging | Eight required tags: six from the request and two stamped by the pipeline (see 1.14) | tagging.md |
| Resilience | Recovery tiers and their recovery time and point targets | resilience.md |
| Backup | Where backups go, immutability and retention per tier | backup.md |
| Cost | Budget per account, alerts at 80% and 100%, monthly showback by cost centre | cost.md |
| Keys and secrets | Key ownership and rotation, and where secrets live | keys-and-secrets.md |
| GitHub | Repo settings, rulesets, CODEOWNERS and agent identities | github.md |
| Placement | Rules that recommend a cloud and region | placement.md |
| Guardrails | The cloud-neutral control catalogue, each control mapped to its build in AWS, Azure and GCP (see docs/standards/guardrails.md) | guardrails.md |
| Data classification | Four classes: public, internal, confidential and restricted. Customer data is restricted. The class on each request drives region, placement and offshore access | data-classification.md |
| IaC | Everything as code, read-only consoles, how adoption is measured, the brownfield target, and drift detection | iac.md |

### 1.11 Issues

Every change to this repo starts from a GitHub issue, so each change traces back to a reason. The only exception is the first skeleton commit, since issues need the repo to exist.

- Build work: one issue per build step, with its “done when” as the checklist. An engineer or agent works on a branch, and the pull request says “Closes #n”, often for several issues at once (see 4.2). A person reviews and merges, and the issue closes itself.
- Vend requests: no issue. The pull request from ServiceNow, carrying the ticket number, is the record, and the pipeline does every step after merge. An issue is raised only for hands-on follow-up the pipeline can’t do yet.
- Production changes: every apply to prod raises a standard change in ServiceNow automatically, linked to the pull request, so the bank’s change records stay complete without a manual change form.

An issue is always required before:

- Changing platform/, modules/ or policies/, since those affect every team.
- Changing a standard in docs/standards/ or the intent.
- Adding or extending an exception.
- Switching a workflow on, or changing anything in prod outside a vend request.
- Decommissioning anything outside a Decommission request.

Small fixes, such as a typo in a doc, can go straight to a pull request. Issue templates cover build step, change, bug and exception.

### 1.12 Guardrails

One cloud-neutral catalogue, each control with an ID, mapped to APRA, the Essential Eight, CIS and the ISM, and built natively in each cloud. The full catalogue, split into day-one and phase-two controls, is in docs/standards/guardrails.md.

### 1.13 Day one

The baseline that must be live in every cloud before the first account is vended (the AML agents). Everything else follows in phase two.

| Area | Day one | Phase two |
| --- | --- | --- |
| Guardrails | GR-01 to GR-09 in docs/standards/guardrails.md, from allowed regions to no long-lived keys | GR-10 to GR-14: encryption in transit, approved services, data perimeter, approved AI models, backups by tier |
| Tags | app, owner, cost-centre, environment, data-class and criticality from the request, plus repo and commit from the pipeline | expiry, for temporary resources |
| Standards | Naming, tagging, data classification, environments, identity, guardrails, placement, GitHub | Resilience, backup, cost, keys and secrets, compliance mapping |
| Security services | Audit logging, posture checks and threat detection on in every account | Data discovery, investigations, the security data lake |
| Access | Entra ID groups, read-only console access, deploy roles, break-glass | Domain services, multi-region identity |
| Tooling | Inspection firewall in the hubs (native by default), Sentinel, Cortex XDR, Vault, Artifactory, GitHub Advanced Security | Wiz, Illumio and the rest of docs/spec/tooling.md |

### 1.14 Naming and tags

One convention for all three clouds: lowercase, words joined with dashes, app codes up to 16 characters. Environment codes are sbx, dev, test and prod; region codes are syd, mel and sgp.

| Thing | Pattern | Example |
| --- | --- | --- |
| Team account, subscription or project | app-env | aml-agents-prod |
| Platform account | sec- or infra- plus its job | sec-log-archive |
| Resource | app-env-region-type | aml-agents-prod-syd-bucket |
| Team repo | app | aml-agents |
| Tenant folder | tenants/app/cloud/env/region | tenants/aml-agents/aws/prod/sydney |

A bank with many teams can add its business unit code as a prefix, e.g. fincrime-aml-agents-prod.

Eight tags are mandatory on every resource. Six come from the request, and two are stamped by the pipeline so every resource maps back to its code; anything without them shows up as click ops.

| Tag | Set by | Example |
| --- | --- | --- |
| app | Request, the ServiceNow application ID | aml-agents |
| owner | Request, the app code | aml-agents |
| cost-centre | Request | cc-4521 |
| environment | Vending | prod |
| data-class | Request | restricted |
| criticality | Request: critical, important or standard | critical |
| repo | Pipeline, automatic | aml-agents |
| commit | Pipeline, automatic | the Git commit SHA |

Tag keys are lowercase with dashes in every cloud, so the same keys work as AWS tags, Azure tags and GCP labels. data-class takes one of public, internal, confidential or restricted.

### 1.15 Portability

An app deployed on one cloud today should be able to move to another later with planned rework rather than a rewrite. Three things move differently:

- The app: containers, open standards and the AI gateway keep the code itself largely unchanged.
- The infrastructure: the landing zone, its guardrails and the team's account, subscription or project are rebuilt in the new cloud by vending, from the same request. Nothing about the old cloud's infrastructure carries over.
- Managed services and data: anything cloud-specific (queues, managed databases, identity integrations, AI services) is replaced and its data migrated. This is usually most of the effort, and the exit plan says how.

The landing zone makes the first two cheap; each team keeps its own app portable and owns the third.

- Same everywhere: request format, blueprint names, naming, tags, guardrail IDs, trust zones and the IP plan. Cloud is just a field on the request.
- Containers first: managed Kubernetes or serverless containers are the default runtime, with images in Artifactory rather than one cloud’s registry.
- Open standards: Terraform, OCI images, OpenTelemetry, OCSF and OIDC, so tooling and telemetry don’t change when the cloud does.
- Portable data: open formats and widely supported engines, such as PostgreSQL, by default.
- AI through a gateway: apps call models through the bank’s AI gateway in each cloud, so the model provider can change underneath.
- Cloud-specific services are allowed when they’re worth it, with an exit plan recorded on the request, as APRA CPS 230 expects.

Moving is a Modify request that changes the cloud. The placement standard runs again, vending builds the new home, and the team follows its own migration runbook for data.

## 2. Repo

Issue: create the repo as my ongoing go-to reference for multi-cloud landing zones, kept up to date over time and pointed to whenever landing zones come up.

| Field | Value |
| --- | --- |
| Name | landing-zones |
| Description | Terraform monorepo for secure-by-default multi-cloud landing zones across AWS, Azure and GCP, deployed by GitHub Actions. Ready for any workload, from web apps to AI agents. An ongoing reference, kept current. |
| Topics | terraform, landing-zone, multi-cloud, aws, azure, gcp, ai-security, cloud-security, devsecops, github-actions, reference-architecture, compliance-as-code |
| Licence | MIT, same as sdlc-template. Visibility: public |

### 2.1 Files

- [ ] README.md: what it is, layout, bootstrap and deploy in brief
- [ ] LICENSE (MIT), SECURITY.md with private vulnerability reporting, CONTRIBUTING.md, CODE_OF_CONDUCT.md
- [ ] AGENTS.md and docs/ (intent.md first)
- [ ] .github/CODEOWNERS, issue templates, pull request template, dependabot.yml
- [ ] .gitignore for Terraform (state, .terraform, plan files, tfvars), .gitattributes, .editorconfig

### 2.2 Settings

- [ ] Description and topics (no website link)
- [ ] Ruleset on main: pull request required, no force push (required checks added once workflows are on)
- [ ] Secret scanning with push protection, Dependabot alerts and security updates, private vulnerability reporting
- [ ] Actions: read-only default token, only pinned or allow-listed actions
- [ ] Environments: dev and prod, prod with a required reviewer
- [ ] Labels for cloud (aws, azure, gcp), type and step
- [ ] Wiki and Projects off; social preview image

## 3. Layout

Modules say what gets built, folders say where. The platform team owns the shared layers once per cloud, and every team gets its own folder generated from a request, so adding a team or project means adding a file, not writing code.

### 3.1 Folders

```
landing-zones/
├── .github/
│   ├── ISSUE_TEMPLATE/
│   ├── workflows/
│   ├── CODEOWNERS
│   └── pull_request_template.md
├── agents/
├── blueprints/
│   ├── ai-agent/
│   ├── data-platform/
│   └── web-app/
├── docs/
│   ├── policies/
│   │   └── information-security-policy.md
│   ├── runbooks/
│   ├── standards/
│   │   ├── backup.md
│   │   ├── compliance.md
│   │   ├── data-classification.md
│   │   ├── cost.md
│   │   ├── environments.md
│   │   ├── github.md
│   │   ├── guardrails.md
│   │   ├── iac.md
│   │   ├── identity.md
│   │   ├── keys-and-secrets.md
│   │   ├── naming.md
│   │   ├── placement.md
│   │   ├── resilience.md
│   │   └── tagging.md
│   ├── decisions/
│   │   ├── aws/
│   │   ├── azure/
│   │   ├── gcp/
│   │   └── index.md
│   ├── intent.md
│   └── spec/
│       ├── aws.md
│       ├── azure.md
│       ├── gcp.md
│       ├── identity.md
│       ├── network.md
│       └── tooling.md
├── modules/
│   ├── aws/
│   ├── azure/
│   ├── gcp/
│   └── shared/
├── platform/
│   ├── aws/
│   │   ├── 00-bootstrap/
│   │   ├── 10-org/
│   │   ├── 20-identity/
│   │   ├── 30-logging/
│   │   │   ├── melbourne/
│   │   │   ├── singapore/
│   │   │   └── sydney/
│   │   ├── 40-security/
│   │   ├── 50-network/
│   │   │   ├── melbourne/
│   │   │   ├── singapore/
│   │   │   └── sydney/
│   │   └── 60-transitional/
│   ├── azure/
│   ├── gcp/
│   └── shared/
├── policies/
│   ├── backup/
│   ├── checkov/
│   ├── controls/
│   ├── exceptions/
│   ├── guardrails/
│   ├── opa/
│   └── tagging/
├── requests/
│   ├── migrations/
│   ├── placement/
│   ├── schemas/
│   └── teams/
│       └── aml-agents.yaml
├── scripts/
├── templates/
│   └── team-repo/
├── tenants/
│   └── aml-agents/
│       └── aws/
│           ├── dev/
│           │   └── sydney/
│           └── prod/
│               ├── melbourne/
│               └── sydney/
├── tests/
│   ├── modules/
│   └── policies/
├── AGENTS.md
├── CONTRIBUTING.md
├── LICENSE
├── README.md
└── SECURITY.md
```

azure/ and gcp/ under platform/ have the same layers as aws/. The tenant shown is the AML agents app, as an example.

| Folder | What it holds |
| --- | --- |
| docs/ | intent.md, spec, decisions, standards, runbooks |
| agents/ | Shared skills and prompts for coding agents |
| .github/ | Workflows (disabled), CODEOWNERS, templates |
| requests/ | Team request files, their schema and the placement policy |
| modules/ | Small building blocks per cloud, versioned |
| blueprints/ | Bundles of modules for common workloads |
| templates/ | Starter files for each vended team repo |
| platform/ | Shared layers per cloud, owned by the platform team; shared/ holds the cross-cloud hooks, such as Entra groups, GitHub settings and the Wiz, Sentinel and Panorama connections |
| tenants/ | One folder per team, generated from requests |
| policies/ | Guardrails, tagging, backup and controls mapping |
| scripts/ | Setup and helper scripts |
| tests/ | Module tests and policy tests, run before every merge |

### 3.2 Rules

- Every leaf folder is one Terraform state, so a change can only touch that slice.
- Platform layers apply in number order; tenants only read their outputs.
- Tenants call blueprints, blueprints call modules, and nothing calls a tenant.
- Tenants pin module versions, so a module change rolls out team by team.
- Tenant folders are generated from requests and never hand-edited; teams change them with a Modify request. CODEOWNERS gives platform/ and modules/ to the platform team, and policies/ to security engineering.
- A new cloud is a new folder under modules/, platform/ and the tenant path, with no change to the rest.
- Regional layers (network, logging, tenants) have a folder per region, so a new region is a new folder.

## 4. Build order

The same steps run in each cloud: AWS first, then Azure, then GCP. Each step is one GitHub issue per cloud, and its “done when” lives in that cloud’s spec tab. The cross-cloud tabs (Identity, Network, Guardrails and Tooling) carry their own “done when”s, picked up by the matching step, so nothing is written twice. The AWS and Azure tabs share the same section numbers, and GCP will too.

The repo is code only. Every layer, module and tenant must validate, plan and pass its tests against mocked providers; nothing is applied to a real cloud, and no real accounts, subscriptions or projects are needed. Where a “done when” describes live behaviour, such as a blocked console change, it is proven by a test against mocked providers or by the plan output. A bank adopting the repo adds its own state backends, credentials and workflows to deploy it.

| Step | Layer | What gets built | Spec section |
| --- | --- | --- | --- |
| 1. Bootstrap | 00 | State, pipeline identities, OIDC trust | Section 1 |
| 2. Org | 10 | OUs, management groups, folders | Section 2 |
| 3. Identity | 20 | Entra ID federation and access groups | Section 3 |
| 4. Logging | 30 | Central logs and the security data lake | Section 4 |
| 5. Security | 40 | Guardrail catalogue, data perimeter, security services | Section 5 |
| 6. Network | 50 | IP plan, core network, inspection, hybrid links | Section 6 |
| 7. Edge | 50 | Central WAF, DDoS protection, firewall policies | Section 7 |
| 8. Backup | 40 | Central vaults and backup policies | Section 8 |
| 9. Vending | Tenants | Requests, placement, tenant account and team repo | Section 9 |
| 10. Transitional | 60 | Brownfield intake | Section 10 |
| 11. AI platform | Tenants | Inference gateway, agent runtime and guardrails | Section 11 |
| 12. Operations | All | Patching, evidence, cost | Section 12 |
| 13. Bank controls | All | Approved services, key custody, retention, DR | Section 13 |
| 14. Pipeline | All | Workflows switched on one at a time, required checks added | Below |
| 15. Tooling | All | Phase-two tools connected across clouds | Tooling tab |

Steps 1 to 8 together deliver the day-one baseline in 1.13. Nothing is vended in step 9 until it’s live.

Pipeline done when: a deliberately insecure change gets blocked on its pull request.

### 4.1 Testing

- terraform fmt, validate and tflint in every folder.
- terraform test files for every module, with mocked providers so they run without cloud access.
- Policy tests: OPA and Checkov rules run against sample plans, including a deliberately insecure one that must fail.
- Runs locally through lefthook from day one, and on every pull request once the workflows are on.

### 4.2 Handover

Claude Code builds the repo from this doc, step by step.

1. Kickoff: create the public repo from scratch, set its description, topics and settings (2.1 and 2.2), and commit the doc as docs/ (intent, decisions, specs, standards).
2. Issues: Claude Code turns each build step’s “done when” into a GitHub issue, one per step per cloud, grouped into milestones: Repo, AWS, Azure, GCP and Cross-cloud. Issues live in GitHub, not in this doc, so the doc stays the spec and the issues track progress.
3. Build: one short-lived branch at a time, and one pull request for roughly every two hours of work. A pull request closes all the issues it finishes, so branches and pull requests stay few. Each one passes terraform validate and the tests with mocked providers before it’s opened; every other guardrail is built but left switched off.
4. Merge: during the bootstrap build, each pull request merges itself once its checks pass, with no review needed, since nothing is deployed. When the owner says the build is done and asks for it, the guardrail chain in 1.8 is switched on, one piece at a time, and what it finds is fixed. From then on, a person approves every merge.
5. Finish: every issue closed, every check passing, versions checked against the latest providers and modules, and the README carrying the disclaimer.
