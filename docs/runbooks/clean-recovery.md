# Clean recovery

| | |
| --- | --- |
| Use when | Ransomware or another destructive event has hit a workload, and its data or hosts can't be trusted |
| Who | The app team restores, SRE and security run the scans, the incident lead approves cut-over |
| Related | [Incident response](incident-response.md), [DR test](dr-test.md), [Backup standard](../standards/backup.md) |

## Prerequisites

- The incident is open and the affected account, subscription or project is contained ([incident response](incident-response.md)).
- The clean recovery environment, built empty by the platform's 40-security layer, with no network path to the group or the internet ([decision 0078](../decisions/0078-clean-recovery.md)). The specs list it with the other security accounts, subscriptions and projects ([AWS](../spec/aws.md), [Azure](../spec/azure.md), [Google Cloud](../spec/gcp.md)).

  | Cloud | Code | Where restores land | Isolation | Access and restore rights |
  | --- | --- | --- | --- | --- |
  | AWS | [`recovery.tf`](../../platform/aws/40-security/recovery.tf), [`scp-recovery-isolation.json.tftpl`](../../policies/guardrails/aws/scp-recovery-isolation.json.tftpl) | `sec-recovery`, vault `lz-recovery` in Melbourne (`ap-southeast-4`), which takes copies only from the central vault account | SCP `lz-scp-recovery-isolation`, with no exemption: no peering, transit gateway, Cloud WAN, VPN, Direct Connect, shared networks or internet gateways | Break-glass. The central vault account copies the recovery point into `lz-recovery`; AWS Backup then restores it with the `lz-recovery-restore` role |
  | Azure | [`recovery.tf`](../../platform/azure/40-security/recovery.tf) | `sec-recovery`, `rg-lz-recovery-mel` in Australia Southeast | Policy `lz-recovery-isolation`: no peering, gateways, connections, virtual hubs or WANs, private link, public IPs or NAT; `lz-recovery-private-subnets`: no default outbound access | PIM for `recovery_group_id`: Backup Operator on the central vault and Contributor on the recovery group. Cross Subscription Restore must stay on for the central vault |
  | Google Cloud | [`recovery.tf`](../../platform/gcp/40-security/recovery.tf) | `sec-recovery`, restored from the central vault in Melbourne (`australia-southeast2`) | Org policies on the project: no Shared VPC, peering, VPN, Interconnect, external IPs or Cloud NAT | PAM entitlement `lz-clean-recovery` in `sec-recovery` for `cld-recovery` and the backup admins; `lz-clean-recovery-restore` gives backup admins Restore User on the vault project. Both approved by `cld-pim-approvers`. The vault's service agent creates the instance |

- Access to the central backup vault copy in Melbourne, through PIM, PAM or break-glass, not through the affected environment's credentials.

## Steps

1. Isolate: cut the affected environment's network routes and revoke its workload credentials. Keep it running for evidence.
2. Pick a restore point from before the first sign of compromise. Security confirms the time from the detection timeline.
3. Restore into the clean recovery environment from the immutable central copy. AWS: copy the recovery point from the central vault into `lz-recovery`, then restore it in `sec-recovery` (AWS Backup copies across accounts, then restores; it doesn't restore straight into another account). Azure: restore a vault-tier point from the central vault into `sec-recovery` in Australia Southeast (cross-region and cross-subscription restore). Google Cloud: a backup admin restores from the central vault with `sec-recovery` as the target project. Commvault for servers and databases. A network for the restore is added in `sec-recovery`, never linked to anything; on AWS and Google Cloud GR-05 still applies, so it comes through the pipeline or break-glass.
4. Scan the restored data and hosts: malware scan, integrity checks against the signed evidence manifest where one exists, and the cloud's posture checks on the new environment. `sec-recovery` has no internet path, so scan with the cloud's own services from the security tooling account, or bring tools in as images.
5. Redeploy the app from the pipeline into a vended environment, and move the scanned data there through the backup service (a new recovery point restored at the target), never over a network link. Don't copy binaries or configuration from the affected one, and don't serve from `sec-recovery`: it stays isolated.
6. Rotate every secret and key the affected environment could read.
7. The incident lead approves cut-over. Route traffic to the redeployed environment, then empty `sec-recovery` for the next use.

## Verify

The scans are clean, the business checks pass, and the measured recovery time and data loss are recorded against the tier's RTO and RPO as evidence for CPS 230.

## Rollback

Keep traffic on the affected environment's failover path, or stay offline, until a clean restore passes. If no restore point passes the scans, step back to an earlier one and repeat from step 3.
