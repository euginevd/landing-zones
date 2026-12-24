# Standards

The rules every cloud build must meet. Each standard traces to the [information security policy](https://github.com/euginevd/reef-architecture/blob/main/policies/pol-001-information-security.md), has an owner (in the table below), says how it's enforced, and points to the [exceptions register](../../policies/exceptions/README.md) for anything that can't comply. Enforcement in code lives in `policies/`; the [control matrix](control-matrix.md) maps each guardrail to frameworks and evidence.

The group’s cloud standards live in the repo as markdown in docs/standards/, with the enforced version of each in policies/. AGENTS.md tells every agent to read them before changing anything, so anyone who clones the repo and starts an agent gets the enterprise rules with it.

Documents follow the usual policy, standard, procedure split:

- Policies, such as the information security policy, are kept in [reef-architecture](https://github.com/euginevd/reef-architecture/blob/main/policies/README.md), the group's enterprise architecture and governance, risk and compliance (GRC) repository. It also has each policy's owner, approver and status. This repo links to the master and keeps no copy ([decision 0080](../decisions/0080-group-policies.md)).
- Standards that put a policy into practice in the cloud, such as naming, tagging and backup, live in docs/standards/: versioned, changed by reviewed pull request and read by agents.
- Procedures live in docs/runbooks/.

Policies change through the year, not just at annual review. All standards follow version 3.2 of the information security policy and are next reviewed by 19 December 2027; a standard that differs says so under its title. When a policy changes in reef-architecture, someone raises an issue here, and one pull request updates the standard and the guardrail code together. New rules go out in audit mode first, then switch to deny.

| Standard | Owner | Applies from |
| --- | --- | --- |
| [AI agent standard](ai-agents.md) | AI platform | phase two |
| [Ownership attestation standard](attestation.md) | Cloud Centre of Excellence | phase two |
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
