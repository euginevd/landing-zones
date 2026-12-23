# Requirements

Eleven things every platform and app in the group has to meet, each traced from a risk or driver in the [context](context.md) to the control that meets it and the test that proves it. The table is the group's requirements traceability matrix, which links each requirement to its reason, its control and its test. An app's own repo points to these by number and adds its own.

| ID | Risk or driver | Requirement | Control here | Owner | Proved by |
| --- | --- | --- | --- | --- | --- |
| REQ-01 | Customer data mixed between companies | One company can't reach another's data without an approved interface | Company code ([0068](decisions/0068-company.md)), inspection inside segments ([aws/0027](decisions/aws/0027-inspect-inside-segments.md)), company perimeter ([aws/0028](decisions/aws/0028-company-perimeter.md)) | CISO | One company's role is refused by another's storage |
| REQ-02 | Customer data leaked | `restricted` data stays in Sydney and Melbourne | GR-01, GR-08 | Head of cloud | A resource in any other region is refused |
| REQ-03 | Customer data stolen | Only trusted identities and networks reach customer data, and it's never public | GR-02, GR-03, GR-09, GR-12 | CISO | Public storage, a long-lived key and an outside identity are all refused |
| REQ-04 | Service outages | Each workload is back within its tier's time, and each critical operation stays inside its company's tolerance levels | [Recovery tiers](standards/resilience.md), a second region, locked backups | Each company's chief executive | A dated recovery test |
| REQ-05 | Third parties | A critical workload on a material provider has a tested exit plan | [Placement](standards/placement.md) gates and `spec.exitPlan` | Each company's chief executive | The plan and its test date on the request |
| REQ-06 | Contagion | Trouble in one company can be cut off without touching the others | An account per app and environment, and a key area per company ([0069](decisions/0069-company-keys.md)) | CISO | One company's keys are revoked and the others keep working |
| REQ-07 | Model risk | Only approved AI models are used, and a person decides anything material | GR-13, and the [AI policy](intent.md#ai-policy) | Head of cloud for the models, each company for the decisions | An unapproved model is refused, and each app's decision records |
| REQ-08 | Model risk | Every agent has its own identity and can be stopped | [AI agent standard](standards/ai-agents.md), [kill switch](runbooks/ai-kill-switch.md) | Head of cloud | A kill switch drill |
| REQ-09 | Clean record with regulators | Every change has a reason, an approver and a pipeline run | GR-05 and the [delivery spec](spec/delivery.md) | Head of cloud | A change by hand is refused or flagged |
| REQ-10 | Clean record with regulators | Logs are complete, locked and kept for seven years | GR-06, [retention](decisions/0034-retention.md) | CISO | Turning a log off is refused |
| REQ-11 | Lower cost to serve | Every account stays inside its monthly budget, and someone acts on each alert | A budget with alerts on each account ([cost standard](standards/cost.md)) | Head of cloud | An alert that reached its owner |

## Evidence

Four levels say how far each control has got. Every platform and app in the group uses the same words:

1. **Designed:** written down, and not in a repo yet.
2. **In code:** in the repo, with no test of its own.
3. **Tested with mocks:** has a test that runs without a cloud account.
4. **Proven live:** tested in a real cloud.

This repo is code only ([0026](decisions/0026-code-only.md)), so its evidence stops at level 3. An organisation that deploys it runs the last column and records the date.

Inherent risk is the level before any controls, and residual risk is what's left once they work. A residual risk counts only once its controls are proven live, so until then each risk is treated as if it's still at its inherent level.

| Control | Requirements | Level | What a live test adds |
| --- | --- | --- | --- |
| Guardrails GR-01 to GR-14 | REQ-02, 03, 07, 09, 10 | Tested with mocks | Each cloud refuses or flags the real call |
| Company code, network split, perimeter and key areas | REQ-01, 06 | Tested with mocks | One company's role is refused by another's bucket, and revoking one company's keys leaves the rest working |
| Locked backups and the clean recovery account | REQ-04 | Tested with mocks | A timed restore |
| Second region for critical apps | REQ-04 | Tested with mocks | A dated failover test |
| Exit plan on the request | REQ-05 | Tested with mocks | A rehearsed exit, with its date |
| AI kill switch, by hand and at the budget | REQ-08 | Tested with mocks | A drill that stops a running agent |
| Pipeline trust: only the approved plan, from the right repo and environment | REQ-09 | Tested with mocks | The same attempts in a sandbox |
| Budget with alerts at 80% and 100% on each account | REQ-11 | Tested with mocks | An alert that reaches its owner, and someone acts on it |
| Requests through ServiceNow | REQ-09 | Designed | A request approved in ServiceNow opens its pull request |

## Service levels

What a team can expect from the platform. These are starting figures made up for this design, not measurements. SREs report on them monthly, and reset them once there's real use to go on.

| Service | Measure | Target |
| --- | --- | --- |
| Vending | Approved request to ready accounts | 1 business day, for 95% of requests |
| Deploy pipeline | Available | 99.5% a month |
| Network hubs and central edge | Available, per region | 99.95% a month |
| Shared AI gateways | Available | 99.9% a month |
| Security logs | Reach Sentinel | Within 15 minutes, for 99% of events |

A target missed two months in a row goes to the head of cloud with a plan to fix it.
