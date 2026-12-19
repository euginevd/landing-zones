# AWS 20-identity

Sign-in and access for people, through IAM Identity Center federated with Entra ID. Spec: docs/spec/aws.md section 3.

## What it builds

| Piece | What it does |
| --- | --- |
| IAM Identity Center | In infra-identity, federated with Entra ID (SCIM), replicated to Melbourne with a multi-Region key |
| Permission sets | One per platform group, plus `lz-readonly` for teams (below) |
| Root access | Centralised root access management, so no member account has a root password |
| Break-glass | Emergency access, alarmed in `40-security` |
| Managed Microsoft AD | Phase two, with a trust to on-premises AD (`managed_ad.tf`) |

| Permission set | Group | Session |
| --- | --- | --- |
| lz-platform-admin | cld-platform-admin | 4 hours |
| lz-sre | cld-sre | 4 hours |
| lz-cloudops | cld-cloudops | 8 hours |
| lz-security | cld-security | 4 hours |
| lz-auditor | cld-auditors | 8 hours |
| lz-readonly | team groups, at vending | 8 hours |

People can look; only the pipeline writes (the GR-05 SCP in `40-security`).

## State and regions

One state. Identity Center lives in Sydney and replicates to Melbourne.

## By hand

None.

## Done when

Each group signs in with exactly the access it should have, and no member account has a root password. Tested by `tests/identity.tftest.hcl`.
