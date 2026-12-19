# AWS 20-identity

IAM Identity Center in infra-identity, federated with Entra ID (SCIM), replicated to Melbourne with a multi-Region key; a permission set per platform group plus `lz-readonly` for teams; centralised root access management; break-glass; and, in phase two, AWS Managed Microsoft AD with a trust to on-premises AD.

| Permission set | Group | Session |
| --- | --- | --- |
| lz-platform-admin | cld-platform-admin | 4 hours |
| lz-sre | cld-sre | 4 hours |
| lz-cloudops | cld-cloudops | 8 hours |
| lz-security | cld-security | 4 hours |
| lz-auditor | cld-auditors | 8 hours |
| lz-readonly | team groups, at vending | 8 hours |

People can look; only the pipeline writes (the GR-05 SCP in layer 40).

Done when: each group signs in with exactly the access it should have, and no member account has a root password (`tests/identity.tftest.hcl`).
