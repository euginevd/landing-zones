# Identity spec

Microsoft Entra ID is the group’s single identity provider. The identity team owns the Entra tenant; the landing zone owns how Entra reaches each cloud, all as code.

## 1. Ownership

| Part | Owner | How it’s managed |
| --- | --- | --- |
| Entra tenant, MFA and conditional access | Identity team | Their own process, outside this repo |
| Break-glass accounts and the passkey (FIDO2) method policy | Landing zone | Terraform in `platform/azure/20-identity` (decision 0077) |
| Joiners, movers and leavers | Identity team | Driven by HR through SailPoint |
| Team access groups in Entra | Landing zone | Terraform, created at vending |
| Cloud-side access: permission sets, role assignments, IAM bindings | Landing zone | Terraform, per cloud |
| Pipeline and agent identities | Landing zone | Terraform, per cloud |

## 2. Groups

- Every team gets its Entra groups at vending, named cld-app-env-role, for example cld-amla-prod-readonly.
- Platform groups are fixed: cld-platform-admin, cld-sre, cld-cloudops, cld-security and cld-auditors.
- The pipeline signs in to Entra with an app that can only create and manage groups, nothing else.
- Membership is granted through SailPoint with manager approval and quarterly reviews, never by the platform team.

Done when: vending a team creates its groups in Entra, ready for members.

## 3. People

|  | AWS | Azure | GCP |
| --- | --- | --- | --- |
| Sign-in | IAM Identity Center, federated with Entra and synced by SCIM | Entra ID natively | Cloud Identity, federated with Entra and synced by SCIM |
| Team access | Read-only permission set | Reader role | Viewer role |
| Admin access | Permission sets for platform groups | Roles for platform groups | IAM roles for platform groups |

- Phishing-resistant MFA, such as passkeys, for every cloud sign-in, enforced by Entra conditional access.
- Admin access is just in time through Entra Privileged Identity Management (PIM) for groups: time-boxed, approved and logged.
- Admin access to servers goes through CyberArk, with every session recorded (see docs/spec/tooling.md).

Done when: a team member signs in to each cloud with read-only access, and an admin’s elevated access expires on its own.

## 4. Workloads and pipelines

- GitHub Actions signs in to every cloud through OIDC: IAM roles in AWS, federated credentials on managed identities in Azure, Workload Identity Federation in GCP. No stored secrets.
- No pipeline identity holds or can grant Owner or User Access Administrator. In Azure the deploy identity grants only an allow-listed set of roles, to service principals and groups ([decision azure/0020](../decisions/azure/0020-deploy-rights.md)); the platform admin group's Owner grant is applied by hand.
- Workloads use each cloud’s native identity: IAM roles, managed identities and service accounts. No long-lived keys anywhere.
- Every AI agent gets its own identity: AWS IAM for agents, Microsoft Entra Agent ID in Azure, and Agent Identity on Gemini Enterprise Agent Platform in GCP.

Done when: no access keys, client secrets or service account keys exist in any account.

## 5. Break-glass

- Two emergency accounts per cloud that depend on neither Entra nor the PAM vault (decision 0077).
- They sign in with FIDO2 security keys: passkeys in Azure, the MFA device for the AWS IAM users, and the only accepted passkey for the GCP super admins. Each account has two keys.
- Everything needed to use them sits in two fireproof, dual-control safes at two sites: the keys, their PINs, and for AWS and GCP the password, split in two sealed envelopes. Nothing is kept in CyberArk.
- Azure: the accounts are in the role-assignable `cld-break-glass` group, which the passkey policy targets with attested, device-bound keys, and they stay excluded from every conditional access policy.
- Keys are registered by hand; no cloud lets Terraform do it. GCP's 2-Step Verification enforcement is set in the Admin console.
- Any use raises an alarm to the security team, and each account is tested every quarter, recorded in the [break-glass runbook](../runbooks/break-glass.md).

Done when: each account signs in with only what is in a safe, with Entra and CyberArk unused, and the quarterly test is recorded with its alert.

## 6. Domain services

- Only for servers that must join a domain: AWS Managed Microsoft AD in infra-identity, and the equivalent managed domain service in Azure and GCP, each with a trust to the on-premises AD.

## 7. Resilience

- Entra ID is a global service; AWS IAM Identity Center is replicated to Melbourne.
- Break-glass covers an Entra outage.
