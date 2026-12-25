# Runbooks

Step-by-step procedures for SRE, CloudOps and security. Each one opens with when to use it and who runs it, then Prerequisites, Steps, Verify and Rollback where they apply.

| Runbook | Use when |
| --- | --- |
| [Switch on the guardrails](switch-on-guardrails.md) | The owner says to switch on hooks, workflows, rulesets and scans |
| [AWS first deploy](aws-first-deploy.md) | Deploying the AWS layers and first tenants for real, in order |
| [First deploy checks](first-deploy-checks.md) | Proving in a live cloud what the offline tests can't, stage by stage |
| [Incident response](incident-response.md) | A high or critical security finding on any cloud, or a suspected compromise |
| [AI kill switch](ai-kill-switch.md) | An AI agent misbehaves or is suspected of compromise, or a model is withdrawn |
| [AI red teaming](ai-red-team.md) | An AI agent is due for release, or its model, prompt, tools or data change |
| [Log delivery health](log-delivery-health.md) | Checking that logs arrive, cover everything and stay intact |
| [DR test](dr-test.md) | The yearly DR test for each workload, by tier and cloud |
| [Clean recovery](clean-recovery.md) | Recovering a workload after ransomware or a destructive event |
| [Azure Managed HSM and Thales BYOK](azure-managed-hsm.md) | Activating the Managed HSM and importing Thales keys |
| [Rogue AWS accounts](rogue-accounts.md) | An AWS account turns up outside the organisation |
| [Break-glass](break-glass.md) | Normal admin access is gone in a cloud, and the quarterly break-glass test |

New runbooks start from [template.md](template.md).
