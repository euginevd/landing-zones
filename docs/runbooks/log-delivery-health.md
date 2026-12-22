# Log delivery health

| | |
| --- | --- |
| Use when | Setting up, and then running, the checks that logs arrive, cover everything and stay intact |
| Who | Security operations |
| Why | GR-06 stops people turning logging off, but doesn't prove logs arrive |
| If a check fails | A high-severity SOC ticket (the rules raise a Sentinel incident), escalated to the platform on-call if not fixed within four hours. A gap that covers a security incident is reported with it |

Delivery checks that Sentinel can run are scheduled rules in [detections/](../../detections/), deployed by `platform/azure/30-logging` and tested by `scripts/check-detections.py` (decision 0075). This runbook keeps what can't be a Sentinel rule, and what to do when a rule fires.

| Rule | Fires when | Severity |
| --- | --- | --- |
| [lz-log-source-silent](../../detections/lz-log-source-silent.yaml) | A table or source (subscription, AWS account, Google Cloud project) that logged in at least 120 of the last 168 hours has sent nothing for an hour. Runs hourly, so it fires one to two hours into a gap | High |
| [lz-sentinel-health-failure](../../detections/lz-sentinel-health-failure.yaml) | The `SentinelHealth` table records a failure for a data connector, analytics rule, automation rule or playbook in the last hour | Medium |
| [lz-detection-canary](../../detections/lz-detection-canary.yaml) | The monthly canary event (below) arrives from any cloud | Informational |

## Delivery: are logs still arriving?

Alert when an account, subscription or project that normally logs goes quiet for an hour. `lz-log-source-silent` covers the tables Sentinel receives (`AzureActivity`, `SigninLogs`, `AuditLogs`, `AWSCloudTrail`, `GCPAuditLogs`), and `lz-sentinel-health-failure` covers connector health. Sentinel can't see the checks below that read a cloud's own status, so they stay with each cloud's monitoring.

| Cloud | Check |
| --- | --- |
| AWS | CloudTrail `get-trail-status` on the organisation trail: alert on `LatestDeliveryError` or a `LatestDeliveryTime` older than an hour. Config delivery channel status for each account. |
| Azure | Covered by the rules above. |
| GCP | Cloud Monitoring alert on `logging.googleapis.com/exports/error_count` for each org sink. |

## Canary: does a real event reach a rule?

Monthly, on the first working day. Each step is a harmless change that the cloud's audit log records and that nothing else uses. `lz-detection-canary` must raise an Informational incident for each cloud within two hours. Run each step as the on-call engineer's usual identity, in the platform's own sandbox account, subscription or project, never a tenant's.

| Cloud | Synthetic event | What the rule matches |
| --- | --- | --- |
| AWS | `aws ssm put-parameter --name /lz/lz-detection-canary --type String --value "$(date -u +%F)" --overwrite` | `AWSCloudTrail`: `ssm.amazonaws.com` `PutParameter` naming `lz-detection-canary` |
| Azure | `az group create --name rg-lz-detection-canary --location australiaeast --tags <the seven mandatory tags>`, then `az group delete --name rg-lz-detection-canary --yes` | `AzureActivity`: a resource group write on `rg-lz-detection-canary` |
| GCP | `gcloud pubsub topics create lz-detection-canary`, then `gcloud pubsub topics delete lz-detection-canary` | `GCPAuditLogs`: `google.pubsub.v1.Publisher.CreateTopic` on `lz-detection-canary` |

Record each cloud's incident number in the month's operations log and close the incidents. If a cloud's incident doesn't appear within two hours, treat it as a delivery failure (the table at the top), and check the connector in `SentinelHealth` before the rule.

## Coverage: is everything logging?

Run weekly, and after every vending or brownfield wave.

- AWS: every account in the organisation appears in the trail's logs and in the Config aggregator.
- Azure: Azure Policy compliance for the diagnostic settings assignments shows no non-compliant resources, and every subscription sends activity logs to the central workspace.
- GCP: the org-level aggregated sinks include child projects, and no project has an exclusion filter on audit logs.

A new account, subscription or project inherits logging from the organisation, management group or folder it lands in, so a gap usually means something was created outside vending.

## Integrity: are the logs intact?

Run monthly.

- AWS: `aws cloudtrail validate-logs` over the month, for the organisation trail and the `lz-evidence-reads` trail in sec-forensics, and Object Lock still on the archive buckets in compliance mode.
- Azure: the archive storage immutability policy is still locked, with retention unchanged.
- GCP: the log bucket retention lock is still set, with retention unchanged.

## Access to the archive

Nobody can delete from the archives within retention (Object Lock in compliance mode, locked immutability policies, locked buckets). Read access should be limited to security operations and break-glass. Review who holds it each quarter with the other privileged access reviews, and remove a security tool's access when it's offboarded (`policies/tooling/connectors.yaml`).

A log export used as incident evidence carries the same check for its window, and is collected with a custody manifest ([preserve evidence](incident-response.md#preserve-evidence)).
