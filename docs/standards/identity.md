---
type: standard
owner: Identity team and Cloud Platform
status: current
last-reviewed: 2026-12-19
next-review: 2027-12-19
policy: Information Security Policy v3.2
phase: day one
---

# Identity standard

Microsoft Entra ID is the single identity provider. The full design is in docs/spec/identity.md; this standard sets the rules.

| Who | Gets | How |
| --- | --- | --- |
| Team members | Read-only in their own accounts | Entra group `cld-app-env-readonly`, mapped to a read-only permission set, Reader or Viewer |
| Platform groups | Admin roles just in time | `cld-platform-admin`, `cld-sre`, `cld-cloudops`, `cld-security`, `cld-auditors` through Entra PIM for groups |
| Pipelines | Write in one account | OIDC from one repo to one deploy role, managed identity or service account |
| AI agents | Their own identity | IAM for agents, Entra Agent ID, Agent Identity |
| Break-glass | Emergency admin | Two accounts per cloud, outside Entra, vaulted in BeyondTrust, alarmed |

Rules:

- Phishing-resistant MFA on every human sign-in.
- No access keys, client secrets or service account keys anywhere (GR-09).
- Group membership comes from SailPoint with manager approval; the platform team never adds members.
- Human sessions last at most 8 hours; admin elevation at most 4.
- Offshore engineers get no role in `restricted` prod accounts.

## Enforcement

- GR-09 refuses keys and secrets in each cloud.
- `modules/shared/entra-groups` and each cloud's `20-identity` layer build the groups and their access.
- Membership and reviews run in SailPoint ([decision 0044](../decisions/0044-iga.md)).

## Exceptions

Exceptions go in the [exceptions register](../../policies/exceptions/README.md): one control, one scope, an owner, platform and security approval, and an expiry within 12 months.
