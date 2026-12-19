---
type: index
owner: Cloud Centre of Excellence
status: current
last-reviewed: 2026-12-19
---

# Standards

The rules every cloud build must meet. Each standard traces to the [Information Security Policy](../policies/information-security-policy.md), names an owner and a review date, says how it's enforced, and points to the [exceptions register](../../policies/exceptions/README.md) for anything that can't comply. Enforcement in code lives in `policies/`; the [control matrix](control-matrix.md) maps each guardrail to frameworks and evidence.

The bank’s cloud standards live in the repo as markdown in docs/standards/, with the enforced version of each in policies/. AGENTS.md tells every agent to read them before changing anything, so anyone who clones the repo and starts an agent gets the enterprise rules with it.

Documents follow the usual policy, standard, procedure split:

- Policies, such as the information security policy, are owned by governance, risk and compliance (GRC), approved by executives and kept in the GRC system. Policies are published to all staff, so a read-only copy sits in docs/policies/ for every engineer and agent to read.
- Standards that put a policy into practice in the cloud, such as naming, tagging and backup, live in docs/standards/: versioned, changed by reviewed pull request and read by agents.
- Procedures live in docs/runbooks/.

Policies change through the year, not just at annual review. Each standard records the policy version it follows and a review date. When GRC updates a policy, an issue is raised in the repo (automatically from ServiceNow GRC, or by hand), and one pull request updates the policy copy, the standard and the guardrail code together. New rules go out in audit mode first, then switch to deny.

*Diagram: A policy change flows down to code in one pull request (Policy to code · three tiers and their owners)*

| Standard | Owner | Applies from |
| --- | --- | --- |
| [AI agent standard](ai-agents.md) | AI platform | phase two |
| [Backup standard](backup.md) | Technology Risk | phase two |
| [Compliance standard](compliance.md) | Governance, Risk and Compliance | phase two |
| [Control matrix](control-matrix.md) | Governance, Risk and Compliance | generated |
| [Cost standard](cost.md) | Finance and Cloud Platform | phase two |
| [Data classification standard](data-classification.md) | Chief Data Office | day one |
| [Environments standard](environments.md) | Cloud Centre of Excellence | day one |
| [GitHub standard](github.md) | Cloud Platform | day one |
| [Guardrails standard](guardrails.md) | Security engineering | day one |
| [IaC standard](iac.md) | Cloud Platform | day one |
| [Identity standard](identity.md) | Identity team and Cloud Platform | day one |
| [Keys and secrets standard](keys-and-secrets.md) | Security Architecture | phase two |
| [Naming standard](naming.md) | Cloud Centre of Excellence | day one |
| [Placement standard](placement.md) | Cloud Centre of Excellence | day one |
| [Repo layout standard](repo-layout.md) | platform team | day one |
| [Resilience standard](resilience.md) | Technology Risk | phase two |
| [Tagging standard](tagging.md) | Cloud Centre of Excellence | day one |
| [Trust boundaries](trust-boundaries.md) | Security engineering | day one |

New standards start from [template.md](template.md).
