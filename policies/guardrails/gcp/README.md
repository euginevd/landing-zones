# GCP guardrails

Organization Policy for the group's guardrails (docs/standards/guardrails.md). `org-policies.yaml` lists each GR's managed constraints, and `custom-constraints.yaml` the custom ones, each carrying its GR ID. `platform/gcp/40-security` reads both.

| GR | Constraints |
| --- | --- |
| GR-01 | `gcp.resourceLocations`: Sydney, Melbourne, Singapore |
| GR-02 | No external IPs, no default network, no public Cloud SQL IPs, internal forwarding only |
| GR-03 | Public access prevention, uniform bucket access |
| GR-04 | `gcp.restrictNonCmekServices` for services that hold data |
| GR-05 | IAM deny policy on every folder but Sandbox (`40-security/deny.tf`) |
| GR-06 | Locked org sinks and an IAM deny policy (`30-logging`) |
| GR-07 | Bucket labels (custom); every label checked in the pipeline (OPA) |
| GR-08 | `gcp.resourceLocations` on Production: Australia only |
| GR-09 | No service account keys created or uploaded, no automatic Editor grants |
| GR-10 | No TLS 1.0 or 1.1; SSL policies at TLS 1.2 with a modern profile (custom) |
| GR-11 | `gcp.restrictServiceUsage` allow-list, extended by request |
| GR-12 | VPC Service Controls, phase two |
| GR-13 | `vertexai.allowedModels`; regional endpoints in Australia come from GR-08 on Production |
| GR-14 | Backup plans by label, checked (`modules/gcp/backup`) |

New or changed policies go to the Policy Staging folder first in dry-run, then enforced there, then at the organisation (decision gcp/0004). The stage of each GR is `guardrail_stages` in `40-security`.
