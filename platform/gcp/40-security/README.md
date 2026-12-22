# GCP 40-security

Guardrails, security services, backup, operations and group controls. Spec: docs/spec/gcp.md sections 5, 8, 12 and 13.

## What it builds

| File | What it does |
| --- | --- |
| `guardrails.tf` | One Organization Policy per constraint from [policies/guardrails/gcp](../../../policies/guardrails/gcp), managed constraints first, then custom constraints tagged with their GR ID. Secure by default comes from the `BASE` set: OS Login, Shielded VMs, no serial port, only the group's Cloud Identity customer in IAM |
| `deny.tf` | GR-05: an IAM deny policy on every folder but Sandbox, so only the deploy service accounts (platform, and team ones in `cld-pipelines`) and break-glass change resources |
| `backup.tf` | The central Backup and DR vault in Melbourne for platform projects, with a plan per tier, and an IAM deny policy so only `backup_admin_group`, the deploy service account and break-glass can restore from it or weaken it |
| `recovery.tf` | Org policies on sec-recovery that deny Shared VPC, peering, VPN, Interconnect, external IPs and Cloud NAT, the PAM entitlements to work in it and to restore from the central vault, and the vault agent's role to create restored instances there (decision 0078) |
| `perimeter.tf` | The `lz_customer_data` VPC Service Controls perimeter around infra-ai-platform; vending adds confidential and restricted projects (decision gcp/0010) |
| `operations.tf` | Ops Agent and OS inventory on every server, one metrics scope, platform alerts to email and Datadog, budgets per cost centre and a billing view by cost centre, CA Service under the group's offline root, Certificate Manager, and a read-only Venafi identity |
| `reef_controls.tf` | Autokey CMEK for team folders, Cloud EKM to the group's Thales CipherTrust Manager for restricted data, and the locked seven-year evidence bucket in sec-forensics with its custody signing key |
| `discovery.tf` | Sensitive Data Protection profiles every bucket and BigQuery table in Sydney and Melbourne for customer data, and reports to Security Command Center |
| `main.tf` | Access Approval for all services |
| `tooling.tf` | Vendor connectors at the organisation and server agents, from `policies/tooling/connectors.yaml` |

Compliance reporting uses Security Command Center's CIS benchmark and the group's ISM mapping in docs/standards/compliance.md.

## State and regions

One state, organisation-wide. The backup vault is in Melbourne (`australia-southeast2`).

## By hand

- Each GR moves from Policy Staging in dry-run, to enforced there, to a dry run at the organisation as well (`live-audit`, where GR-10 and GR-11 start), to enforced at the organisation, with `guardrail_stages` (decision gcp/0004).
- Security Command Center Enterprise is activated at the organisation through the console and contract, so it sees every project; its findings go to Sentinel from `30-logging`.
- Access Transparency is switched on through Google Support. The CA and Thales key ceremonies are done by hand (decision gcp/0014).

## Done when

A person can't change a resource outside Sandbox, and Security Command Center shows every project. Tested by `tests/security.tftest.hcl`.
