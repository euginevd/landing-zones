---
policy: Information Security Policy v3.2
owner: Governance, Risk and Compliance
reviewed: 2026-12-19
next-review: 2027-12-19
phase: phase two
---

# Compliance standard

The control mapping lives in `policies/controls/mapping.yaml` as code, keyed by guardrail ID, with where each control is built, how it's enforced, its tests, its limits and its owner. [control-matrix.md](control-matrix.md) is rendered from it, and the policy tests fail if a mapped path disappears. This standard says which frameworks apply and how evidence is collected.

Deploying the landing zone doesn't establish compliance with any of these frameworks. It gives a bank controls and evidence to assess; the bank's own risk, compliance and audit functions decide whether they're effective for its obligations.

| Framework | Scope | Evidence |
| --- | --- | --- |
| APRA CPS 234 | Information security | Guardrail tests, native posture reports, Sentinel |
| APRA CPS 230 | Operational risk, material service providers | Approved services list, DR tests, exit plans on requests |
| Privacy Act 1988 | Personal information | Data classification, GR-08, Macie and equivalents |
| Essential Eight | Maturity level three target | Patch reports, MFA, admin privilege controls |
| CIS Benchmarks | AWS, Azure and GCP foundations | Security Hub CSPM, Defender for Cloud, Security Command Center |
| ISM | Australian Government ISM controls the bank adopts | ISM PROTECTED initiative in Azure, conformance packs in AWS |
| ASD agentic AI guidance | Careful adoption of agentic AI services (2026), Deploying AI systems securely (2024) | GR-13, the AI gateways and the responsibility split in [ai-agents.md](ai-agents.md) |

Evidence is collected continuously by AWS Assurance (Audit Manager only where the bank already uses it; until the provider supports Assurance, Config conformance packs and Security Hub), Defender for Cloud regulatory compliance and Security Command Center compliance.
