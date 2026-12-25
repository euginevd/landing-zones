# First deploy checks

| | |
| --- | --- |
| Use when | A layer or control goes into a live cloud for the first time: the sandbox organisation, then non-production (production guide, section 7) |
| Who | The platform team runs each check. Security signs off the rows marked Sensitive, and the owner signs off the whole list before the first production tenant |

This repo is tested offline only, on mocked providers. Some controls can only be proven in a live cloud: a log arriving in a Sentinel table, a key registered by a person, or a restore landing in an isolated account. Each of those is a row here, in deploy order. A row starts as "not yet run" and records its date and evidence when it passes. A change that only a live account can prove adds its row here (AGENTS.md rule 6).

## Prerequisites

- The layers in the row's Layer column are applied, in order ([AWS first deploy](aws-first-deploy.md) for AWS).
- The Sentinel workspace in `platform/azure/30-logging` is applied before any row that checks an alert.
- Where a row needs a person (keys, safes), two named people are booked.

## Steps

Run the rows top to bottom within each stage. Record the result, date and a link to the evidence (a query result, screenshot or ticket) in the row.

### Stage 1: sandbox organisation

| # | Check | Layer | How | Passes when | Result |
| --- | --- | --- | --- | --- | --- |
| 1 | Detection rules apply as code and the break-glass rule keeps its address | `platform/azure/30-logging` | Plan, then apply | The plan shows `break_glass` moving to `rule["lz-break-glass-sign-in"]`, not destroy and create; four rules exist | Not yet run |
| 2 | Sentinel health logs flow | `platform/azure/30-logging` | Query `SentinelHealth` after an hour | Rows arrive for analytics rules and data connectors | Not yet run |
| 3 | The silent-source and health rules run against real tables | `detections/` | Run `scripts/check-detections.py --live <workspace id>` from the `detections-test` environment | Both queries run without error and the silent-source rule fires when a test table stops | Not yet run |
| 4 | Each cloud's monthly canary is caught (Sensitive) | `detections/` | [Log delivery health](log-delivery-health.md), Canary section | The canary rule raises one incident per cloud within its window | Not yet run |
| 5 | AWS findings and logs reach Sentinel (Sensitive) | AWS `30-logging`, `40-security`; Azure `30-logging` | Set `sentinel`, `guardduty_export` and `aws_feeds`; raise a GuardDuty sample finding | The finding lands in `AWSGuardDuty`; nothing is left in the dead-letter queues | Not yet run |
| 6 | VPC flow logs reach Sentinel | `blueprints/base/aws` (`team-vpc`) | First move flow logs under `vpcflowlogs/` in the blueprint, then re-vend one tenant | Records land in `AWSVPCFlow` | Not yet run |
| 7 | CloudTrail reaches Sentinel | Control Tower's log bucket | Decide how first: Microsoft's guide doesn't cover Control Tower's bucket | Management events land in `AWSCloudTrail` | Not yet run |
| 8 | Defender alerts reach Sentinel once each | Azure `30-logging`, `40-security` | Raise a Defender for Cloud sample alert | It lands in `SecurityAlert`, and Defender XDR and continuous export don't both create an incident | Not yet run |
| 9 | Evidence is signed and verified in each cloud (Sensitive) | `40-security` in each cloud | [Incident response](incident-response.md), Preserve evidence, on a test snapshot | `verify` passes, then fails after one byte changes. Note which JSON field `az keyvault key sign` returns | Not yet run |
| 10 | A read of evidence from outside the forensics group alerts (Sensitive) | `40-security`; Azure `30-logging` | Point Sentinel's AWS S3 connector at the `lz-evidence-reads` queue, turn on UEBA, then read a test object as someone outside the group | The evidence-read alert fires in each cloud, and a read by the forensics group doesn't | Not yet run |
| 11 | Readiness is assessed and a breach alerts | `modules/<cloud>/resilience-readiness` | Vend one important-tier workload; run a Resilience Hub assessment; let one backup go stale | The assessment runs; the Config rule goes non-compliant in Security Hub; the GCP failed-backup alert fires | Not yet run |

### Stage 2: non-production, in the real organisation

| # | Check | Layer | How | Passes when | Result |
| --- | --- | --- | --- | --- | --- |
| 12 | Break-glass works with Entra and CyberArk both down (Sensitive) | `20-identity` in each cloud, `modules/aws/break-glass` | [Break-glass](break-glass.md): register two keys per account, seal the safes, then run the quarterly test | Each account signs in with nothing from Entra or CyberArk, and the Sentinel alert fires | Not yet run |
| 13 | A clean restore lands in `sec-recovery` (Sensitive) | `40-security` in each cloud | [DR test](dr-test.md) for one standard-tier workload, restored per [Clean recovery](clean-recovery.md) | The restore succeeds through the isolation rules and scans clean with no internet path | Not yet run |
| 14 | Singapore's logs land in Sydney (Sensitive) | AWS `30-logging`, `40-security` and `50-network`; `blueprints/ai-agent/aws` | Set `guardduty_export`, then vend one Internal AI workload in Singapore. Make some traffic, a model call and a GuardDuty sample finding | Flow logs and the finding are in Sydney's archive bucket, firewall and model call logs are under `/lz/central/` in Sydney, and `sec-log-archive` has no bucket in Singapore | Not yet run |
| 15 | An app reaches its approved destinations and nothing else (Sensitive) | AWS `50-network`; `blueprints/base/aws/firewall` | Vend `arch-dev`. From a task in its VPC, call `login.microsoftonline.com`, `api.github.com`, `github.com` and `example.com`, then call a model and read a secret through the shared endpoints. Do the same from an app with no approved route | The first two answer and the next two don't. The model and secret calls work. The other app reaches nothing outside | Not yet run |
| 16 | On-premises reaches only the apps that ask (Sensitive) | AWS `50-network`; `blueprints/base/aws/firewall` | From an on-premises machine, open `arch-dev` on 443 and on another port. Then try an app whose request doesn't have `onPrem: true` | Only the first one connects | Not yet run |

## Verify

Every row has a date and evidence, and the owner has signed off the list before the first production tenant.

## Rollback

Not applicable. A failing row blocks the next stage, and its fix goes through a pull request like any other change.
