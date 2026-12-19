# GCP 30-logging

Central logging (docs/spec/gcp.md section 4).

- Org-level aggregated sinks send audit, VPC flow, DNS, firewall and Cloud Identity sign-in logs from every project to `lz-audit` in sec-log-archive: seven years, locked, CMEK, with Log Analytics on.
- Data Access audit logs on for services that hold customer data.
- A second org sink, and Security Command Center findings, go to Pub/Sub for Microsoft Sentinel. Sentinel's GCP connector signs in through a workload identity pool that trusts only the bank's Entra tenant; no keys.
- An IAM deny policy stops anyone but the deploy service account changing or deleting sinks and log buckets.
- Break-glass sign-ins raise a critical alert to SecOps.
