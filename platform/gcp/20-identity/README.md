# GCP 20-identity

Identity for GCP (docs/spec/gcp.md section 3 and docs/spec/identity.md).

- Cloud Identity signs in through Entra ID (SAML profile here; the SSO assignment for the organisation's users is set once in the Admin console). Users and `cld-*` groups are provisioned by SCIM from Entra's Google Cloud connector.
- Groups get standing read roles only. Admin roles come just in time through Privileged Access Manager, approved by `cld-pim-approvers` and expiring on their own; Entra PIM for groups controls who is in each group.
- Team deploy service accounts trust only their team repo through Workload Identity Federation (vending). Agent Identity comes with the AI step.
- Managed Microsoft AD (`gcp.corp.bank.example.com`) with a forest trust to on-premises, switched on with `managed_ad.enabled` once the hub VPC exists and the trust secret is loaded.
- Two break-glass super admins in Cloud Identity, not federated, with hardware keys; Cloud Identity can't be managed by Terraform for users, so they're created by hand and their sign-ins alert from `30-logging`.
