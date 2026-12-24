# ai-agent / aws

Blueprint for an AI agent workload on AWS, in three parts so each runs with one set of credentials:
The `account` and `access` parts and the common workload pieces (state, backup, DR, repo, network and boundary) come from the shared base in [`blueprints/base/aws`](../../base/README.md), which every workload type uses. The workload part here adds only the AI pieces.


| Part | Runs in | What it builds |
| --- | --- | --- |
| account | management | Entra read-only group, the account in its registered OU (Control Tower enrols it), budget with 80% and 100% alerts, GR-08 for confidential and restricted data |
| access | infra-identity | Read-only permission set for the team's group on its account |
| workload | the team's account | State bucket, OIDC plan and deploy roles trusting only the team repo, KMS key, EBS and S3 defaults, backup role and `lz-local` vault, the team repo and its GitHub environment, the AI pieces, and a private VPC when the request asks for one |

Tenant folders call all three in the primary region and only `workload` in the others.

On a first apply the pipeline applies `module.account` first (`-target`), because the workload provider needs the new account ID.

## AI pieces

Short-term memory, a tool gateway, and model invocation logs to Log Archive.

The team repo makes its own application inference profiles, one for each approved model it uses (decision [aws/0026](../../../docs/decisions/aws/0026-team-model-profiles.md)). Name each one `<app>-<env>-<region>-<model>`, such as `amla-prod-syd-haiku`, and copy it from the model's `au.` profile. The deploy role refuses a profile without the account's own `app-code`, `environment` and `cost-centre` tags, and the pipeline's OPA check refuses a name outside the prefix.

The tool gateway has a Cedar policy engine, `<app>_<env>_<region>_tools_policy`, enforcing in prod and logging only in dev and test until the tenant sets `gateway_policy_mode = "ENFORCE"`. The team repo writes the policies; the deploy role can't detach, relax or delete the engine or gateway. Transaction Search is on in each region, so agent spans reach `aws/spans` for AgentCore Observability and online evaluation, with `trace_index_percent` of them indexed (1% by default). See decision [aws/0023](../../../docs/decisions/aws/0023-agent-gateway-policy-and-traces.md).

## App roles

The team repo makes its own IAM roles, agent roles included, and its agents' AgentCore workload identities (decision [aws/0021](../../../docs/decisions/aws/0021-app-roles.md)). The workload part vends what keeps that safe: a `<app>-<env>-boundary` policy, its ARN as `PERMISSIONS_BOUNDARY_ARN`, and a deploy role policy that creates `<app>-<env>-*` roles only with the boundary attached. Roles are made with [`modules/aws/app-role`](../../../modules/aws/app-role/).

## Network

Off by default. `network: { vpc: true, internet: none, onPrem: true }` in the request builds a private VPC in each environment's account, through [`modules/aws/team-vpc`](../../../modules/aws/team-vpc/):

- a /22 from the IPAM pool, with private subnets in three availability zones for critical workloads and two for the rest
- gateway endpoints for S3 and DynamoDB, and no internet gateway or NAT
- a Cloud WAN attachment to the prod or nonprod segment, with on-premises routes only when `onPrem` is true
- the hub's shared Route 53 Profile, so the interface endpoints in infra-network resolve.

The workload part outputs `vpc_id` and `subnet_ids`, and sets `VPC_ID`, `SUBNET_IDS_JSON` and `EXECUTE_API_ID` on the team repo's GitHub environment. The network team accepts prod attachments; see [the first deploy runbook](../../../docs/runbooks/aws-first-deploy.md).
