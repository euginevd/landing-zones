# Clean recovery

| | |
| --- | --- |
| Use when | Ransomware or another destructive event has hit a workload, and its data or hosts can't be trusted |
| Who | The app team restores, SRE and security run the scans, the incident lead approves cut-over |
| Related | [Incident response](incident-response.md), [DR test](dr-test.md), [Backup standard](../standards/backup.md) |

## Prerequisites

- The incident is open and the affected account, subscription or project is contained ([incident response](incident-response.md)).
- The clean recovery environment, built empty by the platform's 40-security layer, with no network path to the group:

  | Cloud | Where restores land | Isolation | Access |
  | --- | --- | --- | --- |
  | AWS | `sec-recovery`, vault `lz-recovery` in Melbourne, which takes copies only from the central vault account | SCP `lz-scp-recovery-isolation`: no peering, transit gateway, Cloud WAN, VPN, Direct Connect or shared networks | Break-glass, or a central-vault admin copies the recovery point across |
  | Azure | `sec-recovery`, `rg-lz-recovery-mel` in Australia Southeast | Policy `lz-recovery-isolation`: no peering, gateways, connections, virtual hubs or private link services | PIM: Backup Operator on the central vault and Contributor on the recovery group, for `recovery_group_id` |
  | Google Cloud | `sec-recovery`, restored into Melbourne | Org policies on the project: no Shared VPC, peering, VPN or Interconnect | PAM entitlement `lz-clean-recovery` for `cld-recovery`, approved by `cld-pim-approvers` |

- Access to the central backup vault copy in Melbourne, through PIM, PAM or break-glass, not through the affected environment's credentials.

## Steps

1. Isolate: cut the affected environment's network routes and revoke its workload credentials. Keep it running for evidence.
2. Pick a restore point from before the first sign of compromise. Security confirms the time from the detection timeline.
3. Restore into the clean recovery environment from the immutable central copy: AWS Backup cross-account restore, Azure Backup cross-region restore into Australia Southeast, Backup and DR restore into a Melbourne project. Commvault for servers and databases.
4. Scan the restored data and hosts: malware scan, integrity checks against the signed evidence manifest where one exists, and the cloud's posture checks on the new environment.
5. Redeploy the app from the pipeline into the clean environment. Don't copy binaries or configuration from the affected one.
6. Rotate every secret and key the affected environment could read.
7. The incident lead approves cut-over. Route traffic to the clean environment.

## Verify

The scans are clean, the business checks pass, and the measured recovery time and data loss are recorded against the tier's RTO and RPO as evidence for CPS 230.

## Rollback

Keep traffic on the affected environment's failover path, or stay offline, until a clean restore passes. If no restore point passes the scans, step back to an earlier one and repeat from step 3.
