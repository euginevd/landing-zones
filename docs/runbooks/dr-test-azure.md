# DR test (Azure)

**Use when:** each workload's yearly DR test (twice a year for critical), or after a material change to a critical workload.
**Who:** the app team runs it; SRE supports; risk receives the result.

| Tier | Pattern | RTO / RPO | Test |
| --- | --- | --- | --- |
| Critical | Active-active, Australia East and Southeast | 15 min / 5 min | Take Australia East out of Front Door's origin group and fail Cosmos DB over to Australia Southeast, run for an hour, then restore |
| Important | Warm standby in Australia Southeast | 4 h / 1 h | Scale up Australia Southeast, fail over, run business checks |
| Standard | Backup and restore | 24 h / 24 h | Cross-region restore from the team's Recovery Services or backup vault into Australia Southeast |

1. Before: in code, the tenant's `dr` output matches the tier (the blueprint test checks this and refuses a critical prod app in one region), and Business Continuity Center shows the workload protected.
2. Run the test in a change window, recording start and finish times.
3. Pass if measured RTO and RPO are within the tier's targets and business checks pass. Record the evidence against CPS 230 in the GRC tool.
4. Fail: raise an issue, fix, and retest within 30 days.
