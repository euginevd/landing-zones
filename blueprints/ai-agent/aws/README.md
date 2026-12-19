# ai-agent / aws

Blueprint for an AI agent workload on AWS, in three parts so each runs with one set of credentials:

| Part | Runs in | What it builds |
| --- | --- | --- |
| account | management | Entra read-only group, the account in its registered OU (Control Tower enrols it), budget with 80% and 100% alerts, GR-08 for customer data |
| access | infra-identity | Read-only permission set for the team's group on its account |
| workload | the team's account | State bucket, OIDC plan and deploy roles trusting only the team repo, KMS key, EBS and S3 defaults, backup role and `lz-local` vault, the team repo and its GitHub environment, the AI pieces, and a private VPC when the request asks for one |

Tenant folders call all three in the primary region and only `workload` in the others.

On a first apply the pipeline applies `module.account` first (`-target`), because the workload provider needs the new account ID.

## AI pieces

One IAM role per agent in the request, an inference profile on an approved Australian model, short-term memory, a tool gateway, and model invocation logs to Log Archive. Each agent's AgentCore workload identity belongs to the team repo, which creates it as `<app>-<env>-<agent>` alongside the agent's runtime (decision [aws/0021](../../../docs/decisions/aws/0021-workload-identities.md)).

## Network

Off by default. `network: { vpc: true, internet: none, onPrem: true }` in the request builds a private VPC in each environment's account, through [`modules/aws/team-vpc`](../../../modules/aws/team-vpc/):

- a /22 from the IPAM pool, with private subnets in three availability zones for critical workloads and two for the rest
- gateway endpoints for S3 and DynamoDB, and no internet gateway or NAT
- a Cloud WAN attachment to the prod or nonprod segment, with on-premises routes only when `onPrem` is true
- the hub's shared Route 53 Profile, so the interface endpoints in infra-network resolve.

The workload part outputs `vpc_id` and `subnet_ids`, and sets `VPC_ID` and `SUBNET_IDS_JSON` on the team repo's GitHub environment. The network team accepts prod attachments; see [the first deploy runbook](../../../docs/runbooks/aws-first-deploy.md).
