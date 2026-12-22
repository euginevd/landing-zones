# Azure 40-security

Policy, security services, backup, operations and group controls. Spec: docs/spec/azure.md sections 5, 8, 12 and 13.

## What it builds

| File | What it does |
| --- | --- |
| `main.tf` | The ALZ default archetypes from `Azure/avm-ptn-alz/azurerm` on the groups `10-org` made (`reef` architecture, `exists: true`), and the same on `reef-canary`. Defaults point at the `30-logging` workspace, AMA identity and DCRs, and the network layer's DNS and DDoS names. Defender for Cloud plans are switched on through `Deploy-MDFC-Reef` (ALZ's `Deploy-MDFC-Config` without CSPM, whose remediation needs Owner); `defender.tf` sets CSPM on each platform subscription and exports its Defender for Cloud alerts and recommendations to the Sentinel workspace (decision 0040); the Defender for Endpoint deployments are left out because Cortex XDR is the EDR |
| `guardrails.tf` | One policy set per GR from [policies/guardrails/azure](../../../policies/guardrails/azure) and built-ins, with the GR ID in the name, metadata and non-compliance message. Australian Government ISM PROTECTED for Defender for Cloud reporting |
| `backup.tf` | Central backup vaults in infra-management: locked immutability, soft delete always on, cross-region restore to Australia Southeast, seven-year retention for critical backups, and a Resource Guard in the security subscription so turning off soft delete, cutting retention or removing protection needs a second person (multi-user authorisation). GR-14 audits unprotected VMs on the canary first |
| `recovery.tf` | The clean recovery resource group in sec-recovery, Australia Southeast, policies that deny peering, gateways, private links, public IPs and NAT and require private subnets, and PIM-eligible restore roles for `recovery_group_id` (decision 0078) |
| `entra.tf` | GR-09: the tenant's default app management policy refuses client secrets and symmetric keys on new apps |
| `operations.tf` | Update Manager patch rings, an Arc private link scope, AMBA alerts through one action group, a service health alert, Event Hubs for Datadog, daily cost exports and a budget per cost centre, and the certificates Key Vault Venafi discovers |
| `reef_controls.tf` | Managed HSM for restricted keys (Thales BYOK, see [the runbook](../../../docs/runbooks/azure-managed-hsm.md)), the sec-forensics evidence store (locked for seven years) with its custody signing key and read logs to Sentinel, and the tenant policy blocking subscriptions moving in or out |
| `tooling.tf` | Vendor connector apps with narrow roles at the group's root, from `policies/tooling/connectors.yaml` |

What a new subscription gets from policy, with no team action: no public IPs in Corp, public network access off on PaaS, TLS 1.2 (GR-10), customer-managed key checks (GR-04) and the Defender plans. People hold Reader only, so nobody but the pipeline changes a resource outside Sandbox (GR-05). AI services take no keys (GR-09) and only regional deployments of approved models (GR-13). Only risk-assessed resource types can be created in landing zones (GR-11; extend `policies/guardrails/azure/approved-services.yaml` by request). Services in Corp are reached through private endpoints only (GR-12); Azure has no tenant-wide perimeter to add to that.

## State and regions

One state, tenant-wide. Backup vaults are in Australia East with restore to Australia Southeast.

## By hand

Each GR moves through stages with `guardrail_stages`: `canary-audit` puts it on `reef-canary` in DoNotEnforce, `canary` enforces it there, `live-audit` adds a DoNotEnforce assignment on `reef` (GR-10, GR-11 and GR-14 start here), and `live` enforces it on `reef`. Move one GR a stage at a time and check the canary subscription's compliance in between (decision azure/0004). Thales BYOK is activated by hand.

## Done when

A person can't change a resource outside Sandbox, and Defender for Cloud shows every subscription against the benchmark. Tested by `tests/security.tftest.hcl`.
