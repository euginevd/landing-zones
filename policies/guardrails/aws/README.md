# AWS guardrails

Native guardrail code for AWS, each statement named with its GR ID (docs/standards/guardrails.md). Loaded by `platform/aws/40-security`.

AWS allows five SCPs (and five RCPs) per target, so controls are grouped:

| File | Type | Controls | Attached to |
| --- | --- | --- | --- |
| `scp-baseline.json.tftpl` | SCP | GR-01, GR-06, GR-09, no leaving the org, no root user | Root |
| `scp-pipeline-only.json.tftpl` | SCP | GR-05 | Every OU except Sandbox |
| `scp-network.json.tftpl` | SCP | GR-02 | Root |
| `scp-data-residency.json.tftpl` | SCP | GR-08 | Confidential and restricted accounts (at vending) |
| `scp-recovery-isolation.json.tftpl` | SCP | Clean recovery: no network path or internet, no exemptions (decision 0078) | sec-recovery |
| `scp-approved-services.json.tftpl` | SCP | GR-10, GR-11, GR-13 (phase two) | Policy Staging first, then Workloads |
| `rcp-data-perimeter.json.tftpl` | RCP | GR-10, GR-12 (phase two) | Policy Staging first, then root |
| `declarative-ec2.json.tftpl` | Declarative (EC2) | GR-02 (VPC BPA bidirectional), IMDSv2, serial console off, image and snapshot sharing blocked, allowed images | Root |
| `tag-policy.json.tftpl` | Tag policy | GR-07 | Root |
| `s3-policy.json` | S3 policy | GR-03 | Root |
| `ai-opt-out.json` | AI services opt-out | | Root |
| `securityhub-policy.json.tftpl`, `inspector-policy.json.tftpl` | Management | Security services on everywhere | Root |
| `bedrock-policy.json.tftpl` | Bedrock policy | GR-13 guardrails on inference | Workloads |
| `upgrade-rollout-policy.json` | Upgrade rollout | Non-prod before prod | Root |
| `chatbot-policy.json` | Chat applications | Teams only, never Slack | Root; Prod gets none |
