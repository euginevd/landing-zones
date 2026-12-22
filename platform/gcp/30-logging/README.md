# GCP 30-logging

Central logs for every project, and the feed to Microsoft Sentinel. Spec: docs/spec/gcp.md section 4.

## What it builds

| Piece | What it does |
| --- | --- |
| Org log sinks | Audit, VPC flow, DNS, firewall and Cloud Identity sign-in logs from every project to `lz-audit` in sec-log-archive: seven years, locked, CMEK, with Log Analytics on |
| Data Access logs | On for services that hold customer data |
| Sentinel feed | A second org sink, and Security Command Center findings, go to Pub/Sub. Sentinel's GCP connector signs in through a workload identity pool that trusts only the group's Entra tenant; no keys |
| Deny policy | An IAM deny policy stops anyone but the deploy service account changing or deleting sinks and log buckets |
| Break-glass alert | Break-glass sign-ins raise a critical alert to SecOps |

## State and regions

One state, organisation-wide.

## By hand

None.

## Done when

An action in any project shows up in sec-log-archive and in Sentinel, and log sinks can't be removed. Tested by `tests/logging.tftest.hcl`.
