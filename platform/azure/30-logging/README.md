# Azure 30-logging

Central logging for Azure. Spec: docs/spec/azure.md section 4, decision azure/0009.

## What it builds

| Where | What |
| --- | --- |
| infra-management | `law-lz-ops-syd`, the operations workspace ALZ recommends; the AMA identity and the VM insights, change tracking and Defender for SQL data collection rules that the ALZ policies point at |
| sec-security-tooling | `law-lz-sentinel-syd` with Microsoft Sentinel, its health events, and one scheduled rule per file in [detections/](../../../detections/) (decision 0075), including the break-glass sign-in alert, the alert on a read of incident evidence from outside the forensics group, the Defender XDR connector, and one AWS S3 connector per AWS region and log type |
| infra-management | `reeflzlogarchsyd`, a seven-year locked immutable archive for activity and Entra logs |

Diagnostic settings and the Azure Monitor Agent for every other subscription come from the ALZ DeployIfNotExists policies assigned in `40-security`, with this layer's outputs as their defaults. Activity logs from every subscription go to the Sentinel workspace, and a data export there copies `AzureActivity` to the seven-year archive (decision azure/0021). That layer also adds the GR-06 policies that stop anyone removing a diagnostic setting. Workspaces and the archive carry delete locks, and both workspaces take Entra-authenticated ingestion only.

Built with native `azurerm` 5.x resources rather than `avm-ptn-alz-management`, which still requires `azurerm` 4.x (decision azure/0014).

## State and regions

One state. Azure keeps one operations workspace for every region, in Australia East.

## By hand

Switch on the Sentinel data lake in the Defender portal (decision azure/0021); it has no Terraform resource yet.

AWS logs reach Sentinel through its AWS S3 connector (decision 0040). The clouds don't read each other's state, so the values are copied once: `sentinel_workspace_guid` from this layer goes into `sentinel` in each AWS `30-logging` region with an archive (Sydney and Melbourne), and each one's `sentinel_feed` output comes back here as `aws_feeds`, keyed by region code.

## Done when

An action in any subscription shows up in the Sentinel workspace and the archive, and log settings can't be removed. Tested by `tests/logging.tftest.hcl`; the evidence read alert by `tests/evidence_read.tftest.hcl`.
