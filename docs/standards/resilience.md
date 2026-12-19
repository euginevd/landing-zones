---
type: standard
owner: Technology Risk
status: current
last-reviewed: 2026-12-19
next-review: 2027-12-19
policy: Information Security Policy v3.2
phase: phase two
---

# Resilience standard

The RTO and RPO below are targets. A workload has demonstrated them only once its DR test has hit them, and the test record is the evidence, not this table.

| Tier | Criticality tag | Pattern | RTO | RPO | DR test |
| --- | --- | --- | --- | --- | --- |
| 1 | `critical` | Active-active across Sydney and Melbourne, three availability zones | 15 minutes | 5 minutes | Twice a year |
| 2 | `important` | Warm standby in Melbourne, two availability zones | 4 hours | 1 hour | Yearly |
| 3 | `standard` | Restore from immutable backups held in Melbourne | 24 hours | 24 hours | Yearly |

- Every workload spans at least two availability zones; critical ones span three.
- Recovery stays in Australia for any `confidential` or `restricted` data.
- Each tier's DR test is recorded as evidence for APRA CPS 230.

## What the landing zone provides, and what the app must build

The landing zone gives a critical workload a second region (a Melbourne tenant folder or region), the network to reach it, backup policies by tag and cross-region backup copies. Active-active and warm standby are app designs: the team builds the replication, traffic steering and data consistency, and only a passed DR test shows the tier is met.

## Platform failure scenarios

Recovery mustn't depend on the thing that failed. Each scenario below names the fallback.

| What fails | Effect | Fallback |
| --- | --- | --- |
| Entra ID | People can't sign in to any cloud or to GitHub through SSO | Break-glass accounts that don't use Entra (identity.md section 5). Their hardware keys are in a safe, so a BeyondTrust outage doesn't block them. |
| Network hub or firewall in a region | Egress, on-premises and cross-cloud traffic from that region stops; private endpoints in the spokes keep working | Fail over to the other Australian region's hub where the workload has one. Break-glass console access doesn't go through the hub. |
| Central logging | New events may be lost or delayed; workloads keep running | Delivery alerts ([log-delivery-health.md](../runbooks/log-delivery-health.md)). Cloud-native logs (CloudTrail event history, Azure activity log, Cloud Audit Logs) keep a short local history while the sink is fixed. |
| GitHub or the pipeline | No changes can be deployed | Wait if you can. For an emergency change, break-glass applies from the locked-down admin workstation with the same code and state, and the change is reconciled through a pull request afterwards. |
| Terraform state | A root can't plan or apply | State is versioned and protected from deletion: restore the previous version. Keep the state stores out of the blast radius of the roots they hold (bootstrap creates them, nothing else changes them). |
| Key management (KMS, Key Vault or Managed HSM, Cloud KMS, external key stores) | Encrypted data and backups can't be read | Keys have deletion windows and purge protection. External keys depend on the bank's HSMs, so their own DR and the key custodians must be part of every DR test (keys-and-secrets.md). |

## Exceptions

Exceptions go in the [exceptions register](../../policies/exceptions/README.md): one control, one scope, an owner, platform and security approval, and an expiry within 12 months.
