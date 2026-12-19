# Azure 40-security

Policy and security services for Azure (docs/spec/azure.md section 5).

| File | Builds |
| --- | --- |
| `main.tf` | The ALZ default archetypes from `Azure/avm-ptn-alz/azurerm` on the groups `10-org` made (`bank` architecture, `exists: true`), and the same on `bank-canary`. Defaults point at the `30-logging` workspace, AMA identity and DCRs, and at the network layer's fixed DNS and DDoS names. Defender for Cloud plans (CSPM, Servers, Containers, Storage, Key Vault, databases) are switched on through `Deploy-MDFC-Config-H224`; the Defender for Endpoint deployments are left out because Cortex XDR is the EDR. |
| `guardrails.tf` | One policy set per GR from [policies/guardrails/azure](../../../policies/guardrails/azure) and built-ins, assigned with the GR ID in the name, metadata and non-compliance message. Australian Government ISM PROTECTED for Defender for Cloud reporting; the Microsoft Cloud Security Benchmark comes with ALZ. |
| `backup.tf` | The central backup vaults in infra-management from `modules/azure/backup-vault`: locked immutability, soft delete always on, cross-region restore to Australia Southeast, seven-year retention for critical backups. GR-14 audits unprotected VMs on the canary first. |
| `entra.tf` | GR-09: the tenant's default app management policy refuses client secrets and symmetric keys on new apps. |

## Staged rollout

`guardrail_stages` sets each GR's stage. `canary-audit` puts it on `bank-canary` in DoNotEnforce, `canary` enforces it there, and `live` adds the enforced assignment on `bank`. Move one GR a stage at a time, checking the canary subscription's compliance in between (decision azure/0004).

## Secure by default

What a new subscription gets from policy, with no team action: no public IPs in Corp (GR-02 and ALZ's Corp archetype), public network access off on PaaS (ALZ `Deny-Public-Endpoints`), secure transfer with TLS 1.2 (GR-10), customer-managed key checks (GR-04), and the Defender plans. People hold Reader only, so nobody but the pipeline changes a resource outside Sandbox (GR-05). The data perimeter (GR-12) follows in phase two.
