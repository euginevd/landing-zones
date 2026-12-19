# Azure 20-identity

Entra ID is native to Azure, so most of [docs/spec/identity.md](../../../docs/spec/identity.md) applies directly (docs/spec/azure.md section 3).

| File | Builds |
| --- | --- |
| `main.tf` | Roles for the five platform groups at management group scope. The groups are PIM for Groups groups from `platform/shared/entra`, so a role is only held while a member's activation lasts (four hours at most). |
| `break_glass.tf` | Two cloud-only Global Administrator accounts on the onmicrosoft.com domain, and the baseline conditional access policies (phishing-resistant MFA, no legacy auth) that leave them out. Their sign-in alert lives in Sentinel (`30-logging`). |
| `domain_services.tf` | Entra Domain Services in infra-identity, hardened (no NTLMv1, TLS 1.0 or RC4), with a forest trust to on-premises AD. Its VNet joins the Sydney hub in `50-network`. |

Team access comes with vending (step 9): Reader for the team's group on its subscription, and a deploy identity per team that trusts only the team's repo. Agent identities come from `modules/azure/agent-identity` (Microsoft Entra Agent ID), used by the AI blueprint.

Break-glass passwords are set by hand during the break-glass ceremony and vaulted in BeyondTrust, so Terraform ignores them.
