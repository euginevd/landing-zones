# Identity standard

Microsoft Entra ID is the single identity provider. The full design is in docs/spec/identity.md; this standard sets the rules.

| Who | Gets | How |
| --- | --- | --- |
| Team members | Read-only in their own accounts | Entra group `cld-app-env-readonly`, mapped to a read-only permission set, Reader or Viewer |
| Platform groups | Admin roles just in time | `cld-platform-admin`, `cld-sre`, `cld-cloudops`, `cld-security`, `cld-auditors` through Entra PIM for groups |
| Pipelines | Write in one account | OIDC from one repo to one deploy role, managed identity or service account |
| AI agents | Their own identity | An IAM role and AgentCore workload identity per agent, made by the team repo inside the vended boundary; Entra Agent ID; Agent Identity |
| App roles (AWS) | What the app's services need, inside the account's boundary | The team repo, through `modules/aws/app-role` |
| Break-glass | Emergency admin | Two accounts per cloud, independent of Entra and CyberArk, signing in with FIDO2 security keys kept in two dual-control safes, alarmed, tested quarterly ([runbook](../runbooks/break-glass.md)) |

Rules:

- Phishing-resistant MFA on every human sign-in.
- Break-glass credentials (keys, PINs, passwords) live only in the break-glass safes, never in CyberArk or any other store (decision 0077).
- No access keys, client secrets or service account keys anywhere (GR-09).
- Group membership comes from SailPoint with manager approval; the platform team never adds members.
- Human sessions last at most 8 hours; admin elevation at most 4.
- Offshore engineers get no role in `restricted` or `confidential` prod accounts (decision 0081).
- On AWS, team repos make IAM roles only through `modules/aws/app-role`: named `<app>-<env>-*`, carrying the account's `<app>-<env>-boundary`, never with admin policies or `*` on `*`.

## Enforcement

- GR-09 refuses keys and secrets in each cloud.
- `modules/shared/entra-groups` and each cloud's `20-identity` layer build the groups and their access.
- Membership and reviews run in SailPoint ([decision 0044](../decisions/0044-iga.md)).

## App roles on AWS

Four layers keep team-made roles inside their account's boundary, each holding if another fails ([decision aws/0022](../decisions/aws/0022-role-guardrails.md)):

| Layer | Catches |
| --- | --- |
| Pull request: Checkov `CKV_LZ_5`, `CKV_LZ_6`, `CKV_AWS_62` | Raw roles, admin managed policies, `*` on `*`, before plan |
| `modules/aws/app-role` | A missing or foreign boundary, platform role names, admin policies, `*` on `*` |
| Deploy role policy | Roles outside `<app>-<env>-*` or without the boundary, admin policies, the platform's roles and the boundary itself |
| SCP `lz-scp-pipeline-only` (GR-05) | The same across the account, whatever the deploy role's policy says |

The boundary allows the agent workload services on the account's own resources and the approved models, and nothing in IAM. The landing zone creates it: the ai-agent blueprint's workload part makes `<app>-<env>-boundary` in each team account, applied through the tenant folder by the landing zone pipeline, and hands its ARN to the team repo as `PERMISSIONS_BOUNDARY_ARN`. Teams can read it, never change it. A service it leaves out needs a landing zone change.

## Exceptions

Exceptions go in the [exceptions register](../../policies/exceptions/README.md): one control, one scope, an owner, platform and security approval, and an expiry within 12 months.
