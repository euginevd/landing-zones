# 0066. Log retention

**Status:** Accepted, 20 December 2026

Partly supersedes [0034](0034-retention.md) (logs; backups are unchanged).

## Context

Banks keep records seven years (the AML/CTF Act and the Corporations Act), and CPS 234 expects logs that can be trusted. Keeping every copy of every log for seven years costs more and adds nothing once one copy is locked.

## Decision

| Copy | Holds | Kept | Protected by |
| --- | --- | --- | --- |
| Control Tower log archive (AWS) | Organisation CloudTrail and Config | 7 years | Control Tower's mandatory controls on the bucket, plus an RCP so nobody can delete log files (GR-06) |
| Regional archive (AWS), Sydney and Melbourne ([0084](0084-singapore-logs.md)) | VPC flow, DNS query and access logs | 7 years | Object Lock in compliance mode |
| Immutable archive (Azure) | Every subscription's activity log (exported from Sentinel, [azure/0021](azure/0021-activity-logs.md)) and Entra logs | 7 years | Locked immutability policy |
| Locked log bucket (GCP) | Audit, flow, DNS, firewall and sign-in logs from every project, by org sink | 7 years | Locked bucket retention |
| Security Lake (AWS, [aws/0024](aws/0024-security-lake.md)) and Sentinel | Normalised copies for search and detection | 1 year | Normal access controls |
| Sentinel data lake (Azure) | Long-term search over Sentinel tables | Set by the SOC, up to 12 years | Normal access controls |

## Rationale

Why: one locked seven-year record per source is enough, and Control Tower already protects its own bucket, so we add only the one rule it lacks.

## Implications

- Investigations past a year read the archive, not Sentinel or Security Lake.
- Security Lake storage stops growing after a year.
- Nobody, including administrators, can delete records from a seven-year copy before it expires.
