# ai-agent / aws

Blueprint for an AI agent workload on AWS, in three parts so each runs with one set of credentials:

| Part | Runs in | What it builds |
| --- | --- | --- |
| account | management | Entra read-only group, the account in its registered OU (Control Tower enrols it), budget with 80% and 100% alerts, GR-08 for customer data |
| access | infra-identity | Read-only permission set for the team's group on its account |
| workload | the team's account | State bucket, OIDC plan and deploy roles trusting only the team repo, KMS key, EBS and S3 defaults, backup role and `lz-local` vault, the team repo and its GitHub environment |

Tenant folders call all three in the primary region and only `workload` in the others. The AI pieces (inference gateway, AgentCore runtime and guardrails) are added in step 11.

On a first apply the pipeline applies `module.account` first (`-target`), because the workload provider needs the new account ID.
