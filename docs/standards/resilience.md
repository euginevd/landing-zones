---
policy: Information Security Policy v3.2
owner: Technology Risk
reviewed: 2026-12-19
next-review: 2027-12-19
phase: phase two
---

# Resilience standard

| Tier | Criticality tag | Pattern | RTO | RPO | DR test |
| --- | --- | --- | --- | --- | --- |
| 1 | `critical` | Active-active across Sydney and Melbourne, three availability zones | 15 minutes | 5 minutes | Twice a year |
| 2 | `important` | Warm standby in Melbourne, two availability zones | 4 hours | 1 hour | Yearly |
| 3 | `standard` | Restore from immutable backups held in Melbourne | 24 hours | 24 hours | Yearly |

- Every workload spans at least two availability zones; critical ones span three.
- Recovery stays in Australia for any `confidential` or `restricted` data.
- Each tier's DR test is recorded as evidence for APRA CPS 230.
