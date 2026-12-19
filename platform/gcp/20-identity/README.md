# GCP 20-identity

Sign-in through Entra ID, just-in-time admin access and directory services. Spec: docs/spec/gcp.md section 3 and docs/spec/identity.md.

## What it builds

| Piece | What it does |
| --- | --- |
| Federation | Cloud Identity signs in through Entra ID (SAML profile). Users and `cld-*` groups are provisioned by SCIM from Entra's Google Cloud connector |
| Access | Groups get standing read roles only. Admin roles come just in time through Privileged Access Manager, approved by `cld-pim-approvers` and expiring on their own; Entra PIM for Groups controls who is in each group |
| Team identities | Team deploy service accounts trust only their team repo through Workload Identity Federation (vending). Agent Identity comes with the AI step |
| Managed Microsoft AD | `gcp.corp.bank.example.com`, with a forest trust to on-premises, switched on with `managed_ad.enabled` |

## State and regions

One state, organisation-wide. Managed AD runs in Sydney and Melbourne.

## By hand

- Set the SSO assignment for the organisation's users once in the Admin console.
- Create the two break-glass super admins in Cloud Identity (not federated, with hardware keys). Terraform can't manage Cloud Identity users; their sign-ins alert from `30-logging`.
- Load the AD trust secret, once the hub VPC exists, before switching on Managed AD.

## Done when

Each group signs in with exactly the access it should have, and admin roles expire on their own. Tested by `tests/identity.tftest.hcl`.
