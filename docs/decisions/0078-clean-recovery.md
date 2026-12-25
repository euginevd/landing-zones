# 0078. Clean recovery environment

**Status:** Accepted, 23 December 2026

## Context

Decision 0048 keeps an immutable backup copy that ransomware can't delete, but doesn't say where a clean restore lands. Restoring straight back into the compromised account, subscription or project can bring the attacker back with the data ([clean recovery](../runbooks/clean-recovery.md)).

## Decision

Each cloud has one empty recovery environment in Melbourne, `sec-recovery`, built by the 40-security layer. It is a clean room for restoring and scanning, not a place to serve production from.

- **No network path.** Nothing in it can peer, attach to a transit gateway, Cloud WAN or virtual hub, run a VPN, ExpressRoute, Direct Connect or Interconnect, take a shared network, or reach the internet. On AWS the isolation SCP has no exemption, break-glass included; the Azure policy and Google Cloud org policies have no exemptions either. Lifting isolation is a reviewed change to the SCP or policy.
- **Access only just in time.** AWS: break-glass. Azure: PIM for the recovery group. Google Cloud: PAM, approved by `cld-pim-approvers`.
- **Restores come from the central copy only.** AWS: the central vault account copies the recovery point into the `lz-recovery` vault, then AWS Backup restores it there with the `lz-recovery-restore` role (AWS Backup can't restore from one account into another; it copies first). Azure: cross-subscription restore of vault-tier points from the central Recovery Services vault, through PIM. Google Cloud: a backup admin restores from the central vault, the group GR-14 lets restore, with Restore User granted through PAM; the vault's service agent creates the instance in `sec-recovery`.
- **Scanning uses the cloud's own services**, which need no internet path from the restored workload (malware and posture scanning from the security tooling accounts).
- **Cut-over doesn't serve from `sec-recovery`.** After the scans pass, the pipeline redeploys the app into a vended environment and the clean data moves there through the backup service; `sec-recovery` is emptied for the next use.

## Alternatives

- Restore into a fresh vended account each time. Slower in an incident, and the guardrails would need to be proven on a new account first.
- Keep break-glass exempt from the AWS isolation, as every other guardrail does. Rejected: the people restoring use break-glass, so the exemption would give them the network path the environment exists to remove.

## Implications

- A restored host can't call back to an attacker or reach production while it's being checked.
- Tooling that needs the internet, such as a scanner that pulls signatures, can't run inside; it has to scan from outside or be brought in as an image.
- Azure Cross Subscription Restore is on by default and must stay on for the central vault. It doesn't support VMs with ADE or customer-managed-key encrypted disks; those need another restore path, proven in the DR test.
- A DR test restores a standard-tier workload into one of these environments and scans it clean before #233 closes.
