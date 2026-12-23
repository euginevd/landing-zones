# Landing zones: architecture vision

*Typically a private repo; shown here as public for sharing purposes, with fictional names, policies and data.*

This is the short, stable statement of what the landing zones are for and the rules they must keep. It says what and why. Who the group is, and the pressures it's under, are in the [context](context.md). How is in the [specs](spec/), [standards](standards/README.md), [decision records](decisions/README.md) and [runbooks](runbooks/README.md), which all trace back to it.

## Purpose

Reef Financial Group, a fictional Australian financial group, needs one secure, compliant foundation in AWS, Azure and GCP that any team can land a workload on, without building anything by hand. Teams ask for what they need, not for a cloud. Vending gives them an account, subscription or project, their own repo, a deploy role and read-only console access, with the guardrails already on.

*A landing zone is the pre-built, secured cloud foundation (accounts, identity, network, logging and guardrails) that every workload lands on.*

The first workload is the anti-money laundering (AML) agents: agents that triage transaction monitoring alerts and draft suspicious matter reports, with an analyst making every decision. It comes in as a Create request like any other team.

The platform is built and run by about 20 engineers (platform, SRE, CloudOps, security), roughly 80% in Australia and 20% in Bengaluru, working alongside AI coding agents.

## Scope

In scope:

- The shared platform in each cloud: organisation, identity, logging, security, network and brownfield intake ([layers](decisions/0007-layers.md)).
- Vending: requests, placement, tenant folders and team repos ([delivery spec](spec/delivery.md)).
- Guardrails, standards and the tests that prove them.
- The repo's own delivery guardrails, from the engineer's laptop to the running agent.

Not in scope:

- Application code. It lives in each team's vended repo.
- Running a real cloud. The repo is code only, validated and tested with mocked providers; an organisation that adopts it adds its own backends and credentials to deploy it ([decision 0026](decisions/0026-code-only.md)).
- Tools the group buys (SIEM, CNAPP, PAM and the rest). The repo connects them ([tooling spec](spec/tooling.md)).

## Principles

1. **No click ops.** Everything a team runs in the cloud goes through a pull request and its pipeline. People get read-only consoles; only the deploy identity writes. Sandbox is the one exception.
2. **Secure by default.** Guardrails are on from the first account. New rules start in audit mode, then deny.
3. **One way in every cloud.** The same request format, blueprint names, naming (with an optional business unit prefix), tags, guardrail IDs, trust zones and IP plan. Cloud is a field on the request.
4. **Config, not code, to grow.** A new team or project is a request file. A new region is a folder. A new cloud is a new folder under modules, platform and tenants.
5. **Rules next to code.** Standards and the code that enforces them change in the same pull request.
6. **Agents propose, people decide.** Agents write and open pull requests under their own identity. A control checks, a person approves, and only the pipeline deploys.
7. **Kept current.** Each cloud's current services, previews included, with a fallback noted ([decision 0036](decisions/0036-previews.md)).

## Group principles

The platform's own principles above follow from the group's, which every platform and app follows. A project that departs from one needs an exception, which only the architecture review board can allow. It records the reason, an owner and an end date within 12 months in a decision. When the exception ends, the project fixes it or asks again.

| Principle | What it says | What it means for a project |
| --- | --- | --- |
| Secure by default | Controls are on from the start | Start in a vended account, and ask for an exception if a control gets in the way |
| Cloud first | New work goes through the landing zone, unless data or latency rules say otherwise | Say why if it has to run somewhere else |
| Buy before build | Build only what sets a company apart or keeps control of Restricted data | Compare a bought product first, and record the choice |
| Reuse before new | Shared platforms and patterns come first | Check what the platform has before adding a tool |
| Business owns its data | Every data set has an owner, a company and a class | Name all three before any data is loaded |
| Everything as code | Infrastructure, policy and settings live in Git and deploy through pipelines | No changes by hand outside Sandbox |
| People decide | AI and automation recommend; a person decides anything material | Design the human step first, and log each decision |
| Design for failure | Every critical service has a tested fallback | Pick a recovery tier and test it |

## AI policy

Every agent meets these ten points before the model risk committee approves it. They're based on Australia's AI Ethics Principles. The [AI agent standard](standards/ai-agents.md) says which of them the platform provides.

1. **Owned:** a named business owner and model owner.
2. **Registered:** in the model inventory and risk-rated.
3. **Human decision:** a person decides anything that materially affects a customer, money or a regulatory report. Code may make small payments within a limit the business owner signs; a model never does.
4. **Approved models:** only those on the list, with Restricted data processed in Australia.
5. **Least data:** each step sees only what it needs, and Restricted data never trains a model.
6. **Tested:** evaluated and red-teamed before release, monitored after.
7. **Fair:** checked for bias across customer groups.
8. **Traceable:** every output traced to its inputs and versions.
9. **Secure:** an identity per agent, least privilege, no long-lived keys.
10. **Stoppable:** a tested kill switch, which stops a team's agents in minutes, and a manual fallback.

## Key requirements

The eleven requirements every platform and app meets, and the test behind each, are in [requirements](requirements.md). The platform's own are below.

### Security

- Least privilege and no long-lived keys. Pipelines sign in through OIDC.
- One cloud-neutral guardrail catalogue (GR-01 to GR-14), built natively in each cloud and mapped to APRA, ASD Essentials, CIS and the ISM ([guardrails](standards/guardrails.md)).
- Logs can't be turned off, and they are kept seven years, locked against deletion.
- Offshore engineers work on all code but never see production customer data.

### Data residency

| Region | Role | Data |
| --- | --- | --- |
| Sydney | Primary | Customer data allowed |
| Melbourne | Disaster recovery; critical apps can run active-active | Customer data allowed |
| Singapore | Asia expansion and non-customer workloads | No Australian customer data |

- Every workload spans at least two availability zones; critical ones span three.
- Region is a field on every request, and policy limits customer data to the Australian regions.
- A new region is a config entry in the platform layers, not new code.

### Resilience

- Recovery tiers that match business impact, with Melbourne as the in-country recovery region ([resilience standard](standards/resilience.md)).
- Critical workloads need an in-country recovery region in the same cloud.
- Critical and important workloads register with their cloud's readiness view between DR tests: AWS Resilience Hub, Resiliency in Azure, and Google Cloud Backup and DR ([decision 0079](decisions/0079-readiness-by-tier.md)).

### AI

- Only approved models can be called, over private paths, with customer data processed in Australia. On Azure and Google Cloud calls go through the group's shared AI gateway. On AWS each app calls Bedrock privately through its own inference profiles, and reaches tools through its own AgentCore Gateway.
- Every agent has its own identity, an owner in the inventory, and a kill switch ([AI agent standard](standards/ai-agents.md)).

### Portability

An app deployed on one cloud today should be able to move to another later with planned rework rather than a rewrite. Three things move differently:

- The app: containers, open standards and one place in the code that calls the model keep it largely unchanged.
- The infrastructure: the landing zone, its guardrails and the team's account, subscription or project are rebuilt in the new cloud by vending, from the same request. Nothing about the old cloud's infrastructure carries over.
- Managed services and data: anything cloud-specific (queues, managed databases, identity integrations, AI services) is replaced and its data migrated. This is usually most of the effort, and the exit plan says how.

The landing zone makes the first two cheap; each team keeps its own app portable and owns the third.

- Same everywhere: request format, blueprint names, naming, tags, guardrail IDs, trust zones and the IP plan. Cloud is just a field on the request.
- Containers first: managed Kubernetes or serverless containers are the default runtime, with images in Artifactory rather than one cloud’s registry.
- Open standards: Terraform, OCI images, OpenTelemetry, OCSF and OIDC, so tooling and telemetry don’t change when the cloud does.
- Portable data: open formats and widely supported engines, such as PostgreSQL, by default.
- AI behind one interface: apps call models through a gateway on Azure and Google Cloud, or a named inference profile on AWS, so the model can change underneath.
- Cloud-specific services are allowed when they’re worth it, with an exit plan recorded on the request, as APRA CPS 230 expects.

Moving is a Modify request that changes the cloud. The placement standard runs again, vending builds the new home, and the team follows its own migration runbook for data.

## Constraints

- APRA CPS 234 and CPS 230, the Privacy Act 1988 and the group's information security policy apply ([compliance](standards/compliance.md)).
- Terraform for the platform, GitHub for code and pipelines, ServiceNow for requests and change records.
- The group's existing estate comes in over time through a Transitional area in each cloud, and must not break on the way ([delivery spec](spec/delivery.md#brownfield-intake)).
- A public reference: fictional names, IDs and data only.

## Success measures

- A team goes from approved request to a ready account, repo and access with no manual step.
- 100% of new accounts are managed as code; brownfield targets are in the [IaC standard](standards/iac.md).
- Every day-one guardrail has code in each cloud, passes its tests and blocks its insecure sample.
- A deliberately insecure change is blocked on its pull request.
- Every change traces to an issue, a pull request and a person who approved it.

## How this changes

| | |
| --- | --- |
| Owner | Platform architecture (the repo owner here; `@reef/platform-owner` in the group) |
| Who proposes | Anyone, SREs included, through an issue labelled Intent |
| Who approves | The owner only, enforced by CODEOWNERS on this file |
| Change class | Intent ([AGENTS.md](../AGENTS.md) section 2) |
| Agents | Never edit it without the owner's approval in that issue; the edit guard hook blocks it |
| Review | Yearly, or when a cloud, region or regulation changes |

This file changes rarely. Detail that changes more often lives elsewhere:

| Moved to | What |
| --- | --- |
| [Delivery spec](spec/delivery.md) | Requests, request types, the vending workflow, issues, the AI SDLC guardrail chain, brownfield intake, testing |
| [Roadmap](roadmap.md) | Build order, day one and phase two, status |
| [Repo layout standard](standards/repo-layout.md) | Folders and layout rules |
| [Naming](standards/naming.md) and [tagging](standards/tagging.md) standards | Names, four-letter app codes and the seven mandatory tags |
| [GitHub standard](standards/github.md) and `scripts/github/` | Who can do what in the repo, description, topics and settings |
| [Standards index](standards/README.md) | The policy, standard and procedure split, and the list of standards |
