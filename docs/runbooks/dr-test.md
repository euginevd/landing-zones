# DR test (AWS)

**Use when:** each workload's yearly DR test, or after a material change to a critical workload.
**Who:** the app team runs it; SRE supports; risk receives the result.

| Tier | Pattern | RTO / RPO | Test |
| --- | --- | --- | --- |
| Critical | Active-active, Sydney and Melbourne | 15 min / 5 min | Shift all traffic to Melbourne with ARC zonal or Region switch, run for an hour, shift back |
| Important | Warm standby in Melbourne | 4 h / 1 h | Scale up Melbourne, fail over, run business checks |
| Standard | Backup and restore | 24 h / 24 h | Restore from the central vault copy in Melbourne into a test account |

1. Before: in code, the tenant's `dr` output and Resilience Hub policy match the tier (checked by the blueprint test), and the latest Resilience Hub assessment shows no policy breach.
2. Run the test in a change window, recording start and finish times.
3. Pass if measured RTO and RPO are within the tier's targets and business checks pass. Record the evidence in Audit Manager if the bank uses it (manual evidence on the CPS 234 assessment), otherwise on the change record.
4. Fail: raise an issue, fix, and retest within 30 days.
