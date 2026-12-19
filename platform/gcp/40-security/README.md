# GCP 40-security

Guardrails and security services for GCP (docs/spec/gcp.md section 5).

| File | Builds |
| --- | --- |
| `guardrails.tf` | One Organization Policy per constraint from [policies/guardrails/gcp](../../../policies/guardrails/gcp), managed constraints first, then custom constraints tagged with their GR ID. Each GR moves from Policy Staging in dry-run, to enforced there, to the organisation (`guardrail_stages`, decision gcp/0004). Secure by default comes from the `BASE` set: OS Login, Shielded VMs, no serial port, only the bank's Cloud Identity customer in IAM. |
| `deny.tf` | GR-05: an IAM deny policy on every folder but Sandbox, so only the deploy service accounts (platform, and team ones in `cld-pipelines`) and break-glass change resources. |
| `backup.tf` | The central Backup and DR vault in Melbourne for platform projects, with a plan per tier. |
| `main.tf` | Access Approval for all services; Access Transparency is switched on through Google Support. |

Security Command Center Enterprise is activated at the organisation through the console and contract, so it sees every project, including new ones; its findings go to Sentinel from `30-logging`. Compliance reporting uses SCC's CIS benchmark and the bank's ISM mapping in docs/standards/compliance.md.
