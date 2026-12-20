# Log delivery health

| | |
| --- | --- |
| Use when | Setting up, and then running, the checks that logs arrive, cover everything and stay intact |
| Who | Security operations |
| Why | GR-06 stops people turning logging off, but doesn't prove logs arrive |
| If a check fails | A high-severity SOC ticket, escalated to the platform on-call if not fixed within four hours. A gap that covers a security incident is reported with it |

The checks aren't in Terraform: the queries belong in the bank's SIEM, and their thresholds depend on its traffic.

## Delivery: are logs still arriving?

Alert when an account, subscription or project that normally logs goes quiet for an hour.

| Cloud | Check |
| --- | --- |
| AWS | CloudTrail `get-trail-status` on the organisation trail: alert on `LatestDeliveryError` or a `LatestDeliveryTime` older than an hour. In the SIEM, events per account per hour against a seven-day baseline. Config delivery channel status for each account. |
| Azure | In Sentinel, `AzureActivity` and `SigninLogs` by subscription, alerting when the newest record is over an hour old. Sentinel's data connector health table for each connector. |
| GCP | Cloud Monitoring alert on `logging.googleapis.com/exports/error_count` for each org sink. In the SIEM, records per project per hour against a seven-day baseline. |

### Who watches the SIEM

Sentinel can't alert on its own intake breaking, because the alert would come through the thing that's broken. A Datadog monitor on Sentinel ingestion per source checks it from outside and pages the platform on-call, not the SOC ([decision 0061](../decisions/0061-tool-coverage.md)). Test it at adoption by pausing one connector in a non-prod workspace.

## Coverage: is everything logging?

Run weekly, and after every vending or brownfield wave.

Check against Wiz's inventory of accounts, subscriptions and projects, not a hand-kept list.

- AWS: every account in the organisation appears in the trail's logs and in the Config aggregator.
- Azure: Azure Policy compliance for the diagnostic settings assignments shows no non-compliant resources, and every subscription sends activity logs to the central workspace.
- GCP: the org-level aggregated sinks include child projects, and no project has an exclusion filter on audit logs.

A new account, subscription or project inherits logging from the organisation, management group or folder it lands in, so a gap usually means something was created outside vending.

## Integrity: are the logs intact?

Run monthly.

- AWS: `aws cloudtrail validate-logs` over the month, and Object Lock still on the archive buckets in compliance mode.
- Azure: the archive storage immutability policy is still locked, with retention unchanged.
- GCP: the log bucket retention lock is still set, with retention unchanged.

## Access to the archive

Nobody can delete from the archives within retention (Object Lock in compliance mode, locked immutability policies, locked buckets). Read access should be limited to security operations and break-glass. Review who holds it each quarter with the other privileged access reviews, and remove a security tool's access when it's offboarded (`policies/tooling/connectors.yaml`).
