# Policies

The enforced versions of the standards in docs/standards/.

| Folder | Holds |
| --- | --- |
| `guardrails/` | Native guardrail code per cloud (SCPs, RCPs, Azure Policy, org policy constraints), each named with its GR ID |
| `controls/` | Mapping of each guardrail to APRA, the Essential Eight, CIS and the ISM |
| `exceptions/` | The exceptions register: one file per exception, with an owner and an expiry |
| `opa/` | OPA (Rego) rules run against Terraform plans, with tests |
| `checkov/` | Custom Checkov checks |
| `tagging/` | The tagging rule as code |
| `backup/` | Backup tiers as code, shared by the three clouds |
