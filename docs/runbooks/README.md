# Runbooks

Procedures for SREs, CloudOps and security. Each runbook says when to use it, who can run it, and the steps.

| Runbook | Use when |
| --- | --- |
| [switch-on-guardrails.md](switch-on-guardrails.md) | The owner says to switch on hooks, workflows, rulesets and scans |
| [aws-first-deploy.md](aws-first-deploy.md) | Deploying the AWS layers and first tenants for real, in order |
| [incident-response.md](incident-response.md) | A high or critical AWS security finding, or a suspected compromise |
| [log-delivery-health.md](log-delivery-health.md) | Setting up and running the checks that logs arrive, cover everything and stay intact |
| [ai-kill-switch.md](ai-kill-switch.md) | An AI agent misbehaves or is suspected of compromise, or a model is withdrawn |
| [dr-test.md](dr-test.md) | Yearly DR test for each AWS workload, by tier |
| [dr-test-azure.md](dr-test-azure.md) | Yearly DR test for each Azure workload, by tier |
| [incident-response-azure.md](incident-response-azure.md) | A high or critical Defender or Sentinel incident on Azure |
| [azure-managed-hsm.md](azure-managed-hsm.md) | Activating the Managed HSM and importing Thales keys |
| [rogue-accounts.md](rogue-accounts.md) | An AWS account turns up outside the organisation |
| [dr-test-gcp.md](dr-test-gcp.md) | Yearly DR test for each GCP workload, by tier |
| [incident-response-gcp.md](incident-response-gcp.md) | A high or critical SCC or Sentinel finding on GCP |
