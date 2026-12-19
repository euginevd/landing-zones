# Azure 20-identity

Roles, break-glass and directory services. Entra ID is native to Azure, so most of [docs/spec/identity.md](../../../docs/spec/identity.md) applies directly. Spec: docs/spec/azure.md section 3.

## What it builds

| File | What it does |
| --- | --- |
| `main.tf` | Roles for the five platform groups at management group scope. The groups are PIM for Groups groups from `platform/shared/entra`, so a role is only held while a member's activation lasts (four hours at most) |
| `break_glass.tf` | Two cloud-only Global Administrator accounts on the onmicrosoft.com domain, and the baseline conditional access policies (phishing-resistant MFA, no legacy auth) that leave them out. Their sign-in alert lives in Sentinel (`30-logging`) |
| `domain_services.tf` | Entra Domain Services in infra-identity, hardened (no NTLMv1, TLS 1.0 or RC4), with a forest trust to on-premises AD. Its VNet joins the Sydney hub in `50-network` |

Team access comes with vending: Reader for the team's group on its subscription, and a deploy identity per team that trusts only the team's repo. Agent identities come from `modules/azure/agent-identity` (Microsoft Entra Agent ID), used by the AI blueprint.

## State and regions

One state, tenant-wide. Domain Services runs in Australia East.

## By hand

Break-glass passwords are set during the break-glass ceremony and vaulted in BeyondTrust, so Terraform ignores them.

## Done when

Each group signs in with exactly the access it should have, and admin roles expire on their own. Tested by `tests/identity.tftest.hcl`.
