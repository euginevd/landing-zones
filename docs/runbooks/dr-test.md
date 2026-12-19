---
type: runbook
owner: app teams, with SRE
status: current
last-reviewed: 2026-12-19
---

# DR test

| | |
| --- | --- |
| Use when | Each workload's yearly DR test (twice a year for critical), or after a material change to a critical workload |
| Who | The app team runs it, SRE supports, risk receives the result |
| Tiers | [Resilience standard](../standards/resilience.md) |

## Prerequisites

- In code, the tenant's `dr` output matches its tier. The blueprint test checks this and refuses a critical prod app in one region.
- The cloud's resilience view shows the workload protected: Resilience Hub with no policy breach (AWS), Business Continuity Center (Azure), the Backup and DR console (GCP).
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

Pass if the measured RTO and RPO are within the tier's targets and the business checks pass. Record the evidence against CPS 230: in the GRC tool, or on AWS in Audit Manager if the bank already uses it, otherwise on the change record.

## Rollback

Shift traffic back (critical), scale the standby down (important), or delete the test restore (standard). If the test fails, raise an issue, fix it, and retest within 30 days.
