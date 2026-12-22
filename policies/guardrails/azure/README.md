# Azure guardrails

Custom Azure Policy definitions for the group's guardrails (docs/standards/guardrails.md). Each file is a policy definition named `GR-xx-<name>.json`, with the GR ID in `metadata.grId`. `platform/azure/40-security` loads every file here, adds the built-in policies listed in its `guardrails.tf`, and groups them into one policy set per GR, so each assignment and every non-compliance message carries its GR ID.

| GR | Custom | Built-in |
| --- | --- | --- |
| GR-01 | | Allowed locations, allowed resource group locations |
| GR-02 | `GR-02-deny-public-ip` (Corp) | Network interfaces should not have public IPs |
| GR-03 | | Storage account public access should be disallowed |
| GR-04 | | Storage accounts should use customer-managed keys (audit) |
| GR-05 | | None: people hold Reader only (`20-identity`, vending) |
| GR-06 | `GR-06-deny-diag-delete` | |
| GR-07 | `GR-07-require-tags` | Inherit a tag from the resource group |
| GR-08 | `GR-08-data-residency` | |
| GR-09 | | Tenant app management policy: no client secrets (`40-security/entra.tf`); Azure AI Services key access disabled |
| GR-10 | | Secure transfer, minimum TLS 1.2 |
| GR-11 | `approved-services.yaml` (the list) | Allowed resource types, on Landing Zones |
| GR-13 | `GR-13-approved-ai-models` (regional SKUs and approved models) | |
| GR-14 | Tag-based backup per subscription (`modules/azure/backup-vault`) | Azure Backup should be enabled for VMs (audit) |

New or changed guardrails run on the `reef-canary` hierarchy first, in DoNotEnforce, then enforced on the canary, then live (decision azure/0004). The stage of each GR is the `guardrail_stages` variable in `40-security`.
