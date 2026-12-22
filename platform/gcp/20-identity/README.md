# GCP 20-identity

Sign-in through Entra ID, just-in-time admin access and directory services. Spec: docs/spec/gcp.md section 3 and docs/spec/identity.md.

## What it builds

| Piece | What it does |
| --- | --- |
| Federation | Cloud Identity signs in through Entra ID (SAML profile). Users and `cld-*` groups are provisioned by SCIM from Entra's Google Cloud connector |
| Access | Groups get standing read roles only. Admin roles come just in time through Privileged Access Manager, approved by `cld-pim-approvers` and expiring on their own; Entra PIM for Groups controls who is in each group |
| Team identities | Team deploy service accounts trust only their team repo through Workload Identity Federation (vending). Agent Identity comes with the AI step |
| Break-glass | The two super admins' OU accepts only hardware security keys as passkeys (Cloud Identity policy) |
| Managed Microsoft AD | `gcp.corp.reef.example.com`, with a forest trust to on-premises, switched on with `managed_ad.enabled` |

## State and regions

One state, organisation-wide. Managed AD runs in Sydney and Melbourne.

## By hand

- Set the SSO assignment for the organisation's users once in the Admin console.
- Create the break-glass OU and the two break-glass super admins in it (not federated, two security keys each), and set the OU's ID in `break_glass_org_unit`. Terraform can't manage Cloud Identity users or OUs; their sign-ins alert from `30-logging`.
- On the break-glass OU, in the Admin console: enforce 2-Step Verification with **Only security key**, and turn off super admin account recovery. The Policy API can't write these. Terraform sets the one it can: only hardware security keys count as passkeys there.
- Give the deploy identity a Cloud Identity admin role that can manage security settings, so it can apply that policy. Steps and the sealed passwords are in the [break-glass runbook](../../../docs/runbooks/break-glass.md).
- Load the AD trust secret, once the hub VPC exists, before switching on Managed AD.

## Done when

Each group signs in with exactly the access it should have, and admin roles expire on their own. Tested by `tests/identity.tftest.hcl`.
