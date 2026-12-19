---
policy: Information Security Policy v3.2
owner: Governance, Risk and Compliance
reviewed: 2026-12-19
next-review: 2027-12-19
phase: phase two
---

# Compliance standard

The control mapping lives in `policies/controls/` as code, one file per framework, keyed by guardrail ID. This standard says which frameworks apply and how evidence is collected.

| Framework | Scope | Evidence |
| --- | --- | --- |
| APRA CPS 234 | Information security | Guardrail tests, native posture reports, Sentinel |
| APRA CPS 230 | Operational risk, material service providers | Approved services list, DR tests, exit plans on requests |
| Privacy Act 1988 | Personal information | Data classification, GR-08, Macie and equivalents |
| Essential Eight | Maturity level three target | Patch reports, MFA, admin privilege controls |
| CIS Benchmarks | AWS, Azure and GCP foundations | Security Hub CSPM, Defender for Cloud, Security Command Center |
| ISM | Australian Government ISM controls the bank adopts | ISM PROTECTED initiative in Azure, conformance packs in AWS |

Evidence is collected continuously by AWS Assurance (Audit Manager only where the bank already uses it; until the provider supports Assurance, Config conformance packs and Security Hub), Defender for Cloud regulatory compliance and Security Command Center compliance.
