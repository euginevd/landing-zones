# Roadmap

The build steps, what is day one and what is phase two, and where things stand. Each step is a GitHub issue per cloud, grouped into milestones (Repo, AWS, Azure, GCP and Cross-cloud).

## Status

All fifteen steps are built in code and tested with mocked providers. The repo's own guardrails are built but switched off until the owner says so ([switch-on runbook](runbooks/switch-on-guardrails.md)); the remaining repo setting is tracked in issue #2. Release history is in the [changelog](../CHANGELOG.md).

## Build order

The same steps run in each cloud: AWS first, then Azure, then GCP. Each step is one GitHub issue per cloud, and its “done when” lives in that cloud’s spec. The cross-cloud specs (identity, network, tooling and the guardrails standard) carry their own “done when”s, picked up by the matching step, so nothing is written twice. The AWS, Azure and GCP specs share the same section numbers.

The repo is code only. Every layer, module and tenant must validate, plan and pass its tests against mocked providers; nothing is applied to a real cloud, and no real accounts, subscriptions or projects are needed. Where a “done when” describes live behaviour, such as a blocked console change, it is proven by a test against mocked providers or by the plan output. An organisation that adopts the repo adds its own state backends, credentials and workflows to deploy it.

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
| 13. Group controls | All | Approved services, key custody, retention, DR | Section 13 |
| 14. Pipeline | All | Workflows switched on one at a time, required checks added | Below |
| 15. Tooling | All | Phase-two tools connected across clouds | [Tooling spec](spec/tooling.md) |

Steps 1 to 8 together deliver the day-one baseline below. Nothing is vended in step 9 until it’s live.

Pipeline done when: a deliberately insecure change gets blocked on its pull request ([switch-on runbook](runbooks/switch-on-guardrails.md)).

## Day one and phase two

The baseline that must be live in every cloud before the first account is vended (the AML agents). Everything else follows in phase two.

| Area | Day one | Phase two |
| --- | --- | --- |
| Guardrails | All 14 in docs/standards/guardrails.md. GR-01 to GR-09 and GR-13 enforced; GR-10, GR-11, GR-12 and GR-14 in audit across the group and enforced on the canary | GR-10, GR-11, GR-12 and GR-14 promoted to deny once their findings are clean |
| Tags | app-code, environment, owner, company, cost-centre, data-classification and criticality, plus repo and commit from the pipeline. expiry on temporary resources | None |
| Standards | Naming, tagging, data classification, environments, identity, guardrails, placement, GitHub | Resilience, backup, cost, keys and secrets, compliance mapping |
| Security services | Audit logging, posture checks and threat detection on in every account. Sensitive data discovery and investigation tools on AWS (Macie, Detective), Azure (Defender for Cloud, Sentinel) and Google Cloud (Sensitive Data Protection, Security Command Center). One year of searchable security logs in Security Lake on AWS and the Sentinel data lake, which is switched on by hand | None |
| Access | Entra ID groups, read-only console access, deploy roles, break-glass. On AWS, sign-in runs from Sydney and Melbourne | Managed Active Directory for servers that must join a domain (in code on AWS, off) |
| Tooling | Inspection firewall in the hubs (native by default), Sentinel, Cortex XDR, CyberArk, Artifactory, GitHub Advanced Security | Wiz, Illumio and the rest of docs/spec/tooling.md |

## How the bootstrap build ran

Claude Code built the repo from the spec, one short-lived branch and pull request at a time, each passing `terraform validate` and the mocked tests before it opened. During the bootstrap build, pull requests merged once their checks passed, since nothing is deployed. Once the owner switches the guardrail chain on, a person approves every merge.
