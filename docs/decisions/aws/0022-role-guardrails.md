# 0022. Role guardrails

**Status:** Accepted, 19 December 2026

Builds on [aws/0021](../aws/0021-app-roles.md) (app roles inside a vended boundary).

## Context

Team repos now make their own IAM roles. One control can't hold that on its own. An SCP can check names, boundaries and managed policy ARNs, but it can't see inside a policy a team writes. A boundary caps what a role can do, but only on roles that carry it. A pipeline check is quick to give feedback, but a pipeline can be skipped or misconfigured. The deploy role's own policy can be wrong too.

## Decision

Four layers, each holding even if the one before it fails:

| Layer | Where it's built | What it stops |
| --- | --- | --- |
| Pull request check | Checkov `CKV_LZ_5` and `CKV_LZ_6` in `policies/checkov`, built-in `CKV_AWS_62`, and the team repo's own checks | A raw `aws_iam_role`, an admin managed policy, `*` on `*` inline. Fails before plan, with a message pointing at `modules/aws/app-role` |
| App-role module | `modules/aws/app-role` | Another account's boundary or none, the platform's role names, admin managed policies, `*` on `*` inline |
| Deploy role policy | `blueprints/base/aws/workload/boundary.tf` | Roles not named `<app>-<env>-*`, roles without the boundary, admin managed policies, touching the platform's roles or the boundary |
| SCP `lz-scp-pipeline-only` | `policies/guardrails/aws/scp-pipeline-only.json.tftpl`, applied by `platform/aws/40-security` | Across every account outside Sandbox, for anyone but the identity admins: a role without its account's `*-boundary`; a role not named with the caller's `lz-role-prefix` tag; AdministratorAccess, PowerUserAccess, IAMFullAccess or job-function policies; removing or editing a boundary (GR-05) |

The boundary is the ceiling. Whatever a team writes, a role can only use the agent workload services on its own account's resources and the approved models. It can't change IAM or assume another role. The SCP can't judge a hand-written policy, so the boundary is what caps one, and the pull request check catches it early.

The boundary is created by the landing zone, not the team. The ai-agent blueprint's workload part creates `<app>-<env>-boundary` in each team account, along with the deploy role's policy. The tenant folder (`tenants/<app>/aws/<env>/<region>`) applies it through the landing zone pipeline as the vending role, then sets `PERMISSIONS_BOUNDARY_ARN` on the team repo's GitHub environment. The account baseline tags the deploy role with `lz-role-prefix = <app>-<env>`, and GR-05 already stops team deploy roles retagging themselves.

The SCPs already in place cover the rest of what a role could reach:

| Concern | SCP and statement |
| --- | --- |
| Regions | `lz-scp-baseline` GR01DenyUnapprovedRegions |
| Logging and security services | `lz-scp-baseline` GR06ProtectLogsAndSecurityServices, plus the Security Hub and Inspector management policies |
| IAM users and keys | `lz-scp-baseline` GR09DenyLongLivedKeys (CreateUser, CreateLoginProfile, CreateAccessKey) |
| Network | `lz-scp-network` GR02NoInternetGatewaysOutsideInfraNetwork and GR02NoPublicIpsOnLaunch |
| Models | `lz-scp-ai` GR13ApprovedModelsOnly, GR13BedrockOnlyThroughEndpoints, GR13GuardrailsCantBeRemoved |
| Pipeline identities | `lz-scp-pipeline-only` GR05OnlyThePipelineWrites, GR05ProtectPipelineIdentities |

## Implications

- A misconfigured deploy role, a skipped pull request check or a bad module version still can't produce an unbounded, misnamed or admin role.
- `lz-scp-pipeline-only` is now minified to stay under the 5,120-character SCP limit.
- A team deploy role without the `lz-role-prefix` tag can't create roles at all. Vending sets it, so only a hand-made account would hit this.
- An admin policy can't be granted to any role outside the identity admins, even by a person with write access through break-glass's exemptions. Break-glass is an identity admin, so it still can.
