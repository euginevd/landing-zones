---
type: standard
owner: Governance, Risk and Compliance
status: current
last-reviewed: 2026-12-19
next-review: 2027-12-19
policy: Information Security Policy v3.2
phase: phase two
---

# Compliance standard

The control mapping lives in `policies/controls/mapping.yaml` as code, keyed by guardrail ID, with where each control is built, how it's enforced, its tests, its limits and its owner. [control-matrix.md](control-matrix.md) is rendered from it, and the policy tests fail if a mapped path disappears. This standard says which frameworks apply and how evidence is collected.

Deploying the landing zone doesn't establish compliance with any of these frameworks. It gives a bank controls and evidence to assess; the bank's own risk, compliance and audit functions decide whether they're effective for its obligations.

| Framework | Scope | Evidence |
| --- | --- | --- |
| APRA CPS 234 | Information security | Guardrail tests, native posture reports, Sentinel |
| APRA CPS 230 | Operational risk, material service providers | Approved services list, DR tests, exit plans on requests |
| APRA CPG 235 | Data risk management (guidance) | Data classification, GR-03, GR-04, GR-08, GR-12, GR-14 |
| Privacy Act 1988 | Personal information | Data classification, GR-08, Macie and equivalents |
| Essential Eight | Maturity level three target | Patch reports, MFA, admin privilege controls |
| CIS Benchmarks | AWS, Azure and GCP foundations | Security Hub CSPM, Defender for Cloud, Security Command Center |
| ISM | Australian Government ISM controls the bank adopts | ISM PROTECTED initiative in Azure, conformance packs in AWS |
| ASD agentic AI guidance | Careful adoption of agentic AI services (2026), Deploying AI systems securely (2024) | GR-13, the AI gateways and the responsibility split in [ai-agents.md](ai-agents.md) |

## Who owns what

The landing zone covers only part of each framework. Three owners split the rest:

| Owner | Covers | Examples |
| --- | --- | --- |
| Platform | Controls built into the landing zone and tested here | GR-01 to GR-14, logging, key custody, vending, pipeline trust |
| Workload team | Controls inside their app and its data | App authentication and authorisation, TLS between components, restore tests, agent behaviour ([ai-agents.md](ai-agents.md)) |
| Organisation | Governance no infrastructure can do | Board accountability, materiality assessments, APRA notifications, third-party assurance, staff vetting, the risk register |

A framework row above is met only when all three parts are.

Evidence is collected continuously by AWS Assurance (Audit Manager only where the bank already uses it; until the provider supports Assurance, Config conformance packs and Security Hub), Defender for Cloud regulatory compliance and Security Command Center compliance.

## Exceptions

Exceptions go in the [exceptions register](../../policies/exceptions/README.md): one control, one scope, an owner, platform and security approval, and an expiry within 12 months.
