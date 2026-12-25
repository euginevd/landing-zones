# Resilience standard

![Multi-cloud landing zones: resilience](../images/resilience.svg)

The RTO, RPO and retention below are group-defined targets, not CPS 230 thresholds. CPS 230 asks the group to set operational tolerance levels for its critical operations and test against them; these tiers are how the landing zone meets those levels. A workload has demonstrated a tier only once its DR test has hit it, and the test record is the evidence, not this table.

| Tier | Criticality tag | Pattern | RTO | RPO | DR test |
| --- | --- | --- | --- | --- | --- |
| 1 | `critical` | Active-active across Sydney and Melbourne, three availability zones | 15 minutes | 5 minutes | Twice a year |
| 2 | `important` | Warm standby in Melbourne, two availability zones | 4 hours | 1 hour | Yearly |
| 3 | `standard` | Restore from immutable backups held in Melbourne | 24 hours | 24 hours | Yearly |

- Every workload spans at least two availability zones where the service supports it; critical ones span three.
- A recovery point under a day comes from replication. Backups alone can't meet the critical or important RPO.
- Failover routes traffic to healthy capacity in the recovery region. Nothing is moved.
- After ransomware or a destructive event, recover through a clean recovery environment ([clean recovery](../runbooks/clean-recovery.md)), not straight back into production.
- Recovery stays in Australia for any `confidential` or `restricted` data.
- Each tier's DR test is recorded as evidence for APRA CPS 230.
- Between DR tests, readiness checks catch drift (see below).

## Readiness between DR tests

Every blueprint registers critical and important workloads with its cloud's readiness view and adds a detective check, through `modules/<cloud>/resilience-readiness` in the shared base ([decision 0079](../decisions/0079-readiness-by-tier.md)). Standard workloads get neither.

| | AWS | Azure | Google Cloud |
| --- | --- | --- | --- |
| Readiness view | Resilience Hub: a policy with the tier's RTO, RPO, backup interval and availability target, and a service that finds resources by `app-code` | Resiliency in Azure: a service group holding the subscription, with a zonal resiliency goal | Backup and DR: the vault and a backup plan per tier, attached by `backup-tier` label |
| Detective check | Config rules flag a `backup`-tagged resource with no recovery point in the last 2 hours (critical) or 25 hours (important) | An audit of the built-in "Resources should be Zone Resilient" initiative on the subscription | A log-based alert on a failed scheduled backup |
| Where it lands | Security Hub CSPM, aggregated in sec-security-tooling | Azure Policy compliance, and Sentinel through the activity log | The project's Cloud Monitoring; Security Command Center flags plans removed or weakened, and its findings go to Sentinel |
| What it can't check | Resilience Hub assessment results raise no event; they're read in the console | RTO and RPO goals (preview-only, with no 5-minute RPO) | RTO (backup plans have none) |

Gaps still open: the Azure workload identity needs rights to create service groups, no Sentinel rule raises an incident on the Azure audit events, and team projects have no security channel for the Google Cloud alert.

## Important apps in Sydney only

An important workload gets a Melbourne home when its request names a recovery region. `amla` and `tcla` don't name one: AWS doesn't offer everything they use in Melbourne, so a standby there couldn't run them. They're restored from the Melbourne backups instead, or wait for Sydney, and may miss the 4-hour target if the whole region is lost. The group accepts that risk until the services arrive ([decision 0071](../decisions/0071-important-tier.md)), and reviews it each year.

## What the landing zone provides, and what the app must build

The landing zone gives a critical workload, or an important one that asks, a second region (a Melbourne tenant folder or region), the network to reach it, backup policies by tag and cross-region backup copies. Active-active and warm standby are app designs: the team builds the replication, traffic steering and data consistency, and only a passed DR test shows the tier is met.

## Platform failure scenarios

Recovery mustn't depend on the thing that failed. Each scenario below names the fallback.

| What fails | Effect | Fallback |
| --- | --- | --- |
| Entra ID | People can't sign in to any cloud or to GitHub through SSO | Break-glass accounts that don't use Entra (identity.md section 5). Their keys, PINs and sealed passwords are in two safes, with nothing in CyberArk, so a CyberArk outage at the same time doesn't block them ([runbook](../runbooks/break-glass.md)). |
| Network hub or firewall in a region | Egress, on-premises and cross-cloud traffic from that region stops; private endpoints in the spokes keep working. On AWS, calls to the shared interface endpoints stop too | Fail over to the other Australian region's hub where the workload has one. Break-glass console access doesn't go through the hub. |
| Central logging | New events may be lost or delayed; workloads keep running | Delivery alerts ([log-delivery-health.md](../runbooks/log-delivery-health.md)). Cloud-native logs (CloudTrail event history, Azure activity log, Cloud Audit Logs) keep a short local history while the sink is fixed. |
| GitHub or the pipeline | No changes can be deployed | Wait if you can. For an emergency change, break-glass applies from the locked-down admin workstation with the same code and state, and the change is reconciled through a pull request afterwards. |
| Terraform state | A root can't plan or apply | State is versioned and protected from deletion: restore the previous version. Keep the state stores out of the blast radius of the roots they hold (bootstrap creates them, nothing else changes them). |
| Key management (KMS, Key Vault or Managed HSM, Cloud KMS, external key stores) | Encrypted data and backups can't be read | Keys have deletion windows and purge protection. External keys depend on the group's HSMs, so their own DR and the key custodians must be part of every DR test (keys-and-secrets.md). |

## Exceptions

Exceptions go in the [exceptions register](../../policies/exceptions/README.md): one control, one scope, an owner, platform and security approval, and an expiry within 12 months.
