# DR test

| | |
| --- | --- |
| Use when | Each workload's yearly DR test (twice a year for critical), or after a material change to a critical workload |
| Who | The app team runs it, SRE supports, risk receives the result |
| Tiers | [Resilience standard](../standards/resilience.md) |

## Prerequisites

- In code, the tenant's `dr` output matches its tier. The blueprint test checks this and refuses a critical prod app in one region.
- For a critical or important workload of any type, the tenant's `readiness` output shows it registered (the blueprint tests check this), and the cloud's readiness view shows it protected:
  - AWS: the Resilience Hub service `<app-env>` has no policy breach in its latest assessment, and no `lz-readiness-*-recovery-point` Config rule is NON_COMPLIANT in Security Hub.
  - Azure: the service group `sg-<app-env>` has its zonal goal assigned with no non-zone-resilient resource left unexplained, and the `readiness-zone-resilient` policy assignment is compliant.
  - GCP: every protected resource is attached to its tier's backup plan in the Backup and DR console, and the alert on failed scheduled backups has no open incident.
- A standard workload needs only its backups in the cloud's backup view.
- A change window is booked.

## Steps

1. Record the start time, then run the test for the workload's tier and cloud:

   | Tier | RTO / RPO | AWS | Azure | GCP |
   | --- | --- | --- | --- | --- |
   | Critical (active-active, Sydney and Melbourne) | 15 min / 5 min | Shift all traffic to Melbourne with ARC zonal or Region switch | Take Australia East out of Front Door's origin group and fail Cosmos DB over to Australia Southeast | Drain the Sydney backend from the central load balancer and promote Melbourne replicas (Cloud SQL, AlloyDB or Spanner) |
   | Important (warm standby in Melbourne) | 4 h / 1 h | Scale up Melbourne, fail over | Scale up Australia Southeast, fail over | Scale up Melbourne, fail over |
   | Standard (backup and restore) | 24 h / 24 h | Restore from the central vault copy in Melbourne into a test account | Cross-region restore from the team's vault into Australia Southeast | Restore from the team's Backup and DR vault into a Melbourne project |

2. Critical tier: run on Melbourne for an hour. All tiers: run the business checks.
3. Record the finish time and the measured RTO and RPO.

## Verify

Pass if the measured RTO and RPO are within the tier's targets and the business checks pass. Record the evidence against CPS 230: in the GRC tool, or on AWS in Audit Manager if the group already uses it, otherwise on the change record.

## Rollback

Shift traffic back (critical), scale the standby down (important), or delete the test restore (standard). If the test fails, raise an issue, fix it, and retest within 30 days.
