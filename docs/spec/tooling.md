---
type: reference
owner: security engineering
status: current
last-reviewed: 2026-12-19
---

# Tooling spec


## 1. Overview

Capability first, vendor second. These are the bank’s existing tool standards, set by its security and architecture teams, not by the landing zone. The landing zone builds only the hooks: connectors, identities, agents baked into machine images, and log feeds. It never deploys the tools themselves. The hooks live in platform/shared/, or in each cloud’s layers where they’re cloud-specific.

Each capability is rated by need, and the table runs from required to optional. Required means regulators such as APRA expect it and nearly every bank runs it. Common means most banks run it. Optional means nice to have. The typical choice is this bank’s. A bank that prefers to stay cloud-native, or use open source, can swap in the options on the right; they plug into the same hooks.

| Capability | Need | Typical choice | AWS native | Azure native | GCP native | Open source |
| --- | --- | --- | --- | --- | --- | --- |
| Identity | Required | Microsoft Entra ID | IAM Identity Center | Entra ID | Cloud Identity | Keycloak |
| Code and pipeline | Required | GitHub and GitHub Actions | CodePipeline | Azure DevOps | Cloud Build | GitLab Community Edition |
| Terraform | Required | Terraform CLI | CloudFormation | Bicep | Infrastructure Manager | OpenTofu |
| NGFW | Required | Palo Alto Networks | AWS Network Firewall | Azure Firewall Premium | Cloud NGFW | OPNsense |
| SIEM | Required | Microsoft Sentinel | Security Lake with OpenSearch | Microsoft Sentinel | Google Security Operations | Wazuh |
| EDR | Required | Palo Alto Cortex XDR | GuardDuty runtime monitoring | Defender for Servers | Security Command Center threat detection | Wazuh |
| Vulnerabilities | Required | Qualys | Amazon Inspector | Defender Vulnerability Management | VM Manager vulnerability reports | OpenVAS |
| PAM | Required | BeyondTrust | Session Manager with Identity Center | Entra PIM and Azure Bastion | Privileged Access Manager and IAP | Teleport Community |
| Keys | Required | Thales HSMs | CloudHSM | Azure Managed HSM | Cloud HSM | None; HSMs are hardware |
| Backup | Required | Commvault | AWS Backup | Azure Backup | Backup and DR Service | Velero for Kubernetes |
| Intake | Common | ServiceNow | Service Catalog | None | None | Pull requests raised by hand |
| CNAPP | Common | Wiz | Security Hub | Defender for Cloud | Security Command Center | Prowler |
| Private access | Common | Palo Alto Prisma Access | AWS Verified Access | Entra Private Access | Identity-Aware Proxy | OpenZiti |
| Governance | Common | SailPoint | IAM Access Analyzer | Entra ID Governance | IAM Recommender | midPoint |
| Secrets | Common | HashiCorp Vault | Secrets Manager | Key Vault | Secret Manager | OpenBao |
| Certificates | Common | Venafi | ACM and Private CA | Key Vault certificates | Certificate Manager and CA Service | cert-manager |
| Crypto readiness | Common | Venafi and CipherTrust inventory | KMS and ACM post-quantum TLS | Key Vault and Managed HSM | Cloud KMS post-quantum keys | Open Quantum Safe |
| AI agent inventory | Common | Wiz and ServiceNow | AgentCore Agent Registry | Entra Agent ID | Gemini Enterprise Agent Platform | None |
| Registry | Common | JFrog Artifactory | ECR | Azure Container Registry | Artifact Registry | Harbor |
| Code security | Common | GitHub Advanced Security | Amazon Inspector code security | Defender for Cloud DevOps security | Artifact Analysis | Semgrep, Trivy, Gitleaks |
| Coding agents | Common | GitHub Copilot and Claude Code | Kiro | GitHub Copilot | Gemini Code Assist | None needed |
| Observability | Common | Datadog | CloudWatch | Azure Monitor | Cloud Monitoring | Grafana with OpenTelemetry |
| Segmentation | Optional | Illumio | Security groups | Network security groups | Firewall policies | Calico |
| Cost | Optional | Apptio Cloudability | Cost Explorer and Budgets | Cost Management | Cloud Billing reports | OpenCost |

Done when: every required capability is in place in each cloud, through the typical choice or its fallback, and connected through an identity in this repo.

## 2. Network

### 2.1 NGFW

*A next-generation firewall (NGFW) inspects traffic by app and user, not just by port and address. Security groups and network rules still handle basic filtering inside each network.*

- Each hub has one inspection slot, and the firewall behind it is a switch. The repo deploys the native firewall by default (AWS Network Firewall, Azure Firewall Premium, Google Cloud NGFW), so anyone who clones it can run it. The bank switches on Palo Alto: Cloud NGFW in AWS and Azure, VM-Series in GCP. Routing is the same either way.
- One rule base for on-premises and all three clouds, managed centrally in Panorama, which the security team already runs.
- In AWS, Firewall Manager pushes the Cloud NGFW policies to every account.
- Native tools still cover web application firewalls, DNS filtering and security groups.
- Licences are paid per hub, so firewalls are switched off in sandbox and demo builds.

Need: required. Fortinet and Check Point are just as common. Fallback: each cloud’s native firewall in the same hub.

Done when: one Panorama rule base is enforced in every hub, and a blocked flow is blocked the same way in each cloud.

### 2.2 Segmentation

*Microsegmentation limits which workloads can talk to each other, server by server, so an attacker can’t move freely once inside.*

- Illumio sets one segmentation policy across on-premises and all three clouds, from labels that match the mandatory tags.
- Its main use is hybrid and brownfield servers, including those moved through the Transitional layer. Cloud-native workloads already segment with security groups and network rules as code.
- Added in phase two, in visibility mode before any blocking. Akamai Guardicore is the alternative.

Need: optional. Fallback: security groups and firewall policies as code, which every cloud workload has anyway.

Done when: every brownfield server has an Illumio policy, and traffic outside it is blocked.

## 3. Security

Security works in three layers. The native services in each cloud are the sensors: on from day one in every account, subscription and project, and what the guardrails and auditors rely on. Wiz sits on top as the one view across clouds, ranking what matters. Sentinel is where alerts end up. Native services stay on even with Wiz, so nothing depends on one vendor.

| Job | AWS | Azure | GCP | On top |
| --- | --- | --- | --- | --- |
| Posture and findings in one place | Security Hub and Security Hub CSPM | Defender for Cloud (CSPM) | Security Command Center | Wiz |
| Threat detection | GuardDuty | Defender for Cloud workload plans | Security Command Center threat detection | Sentinel, Cortex XDR |
| Vulnerability scanning | Inspector | Defender Vulnerability Management | Security Command Center, VM Manager | Qualys, Wiz |
| Config history and rules | Config, org aggregator, conformance packs | Azure Policy and Resource Graph | Cloud Asset Inventory, Organization Policy | Wiz |
| Sensitive data | Macie | Defender for Storage sensitive data discovery | Sensitive Data Protection | Wiz DSPM |
| Access analysis | IAM Access Analyzer | Defender for Cloud permissions management, Entra ID Governance | IAM Recommender and Policy Analyzer | Wiz, SailPoint |
| Investigation | Detective | Sentinel and Defender XDR | Google Security Operations | Sentinel |
| Server management | Systems Manager | Update Manager and Azure Arc | VM Manager | Qualys, BeyondTrust |
| Logs out to the SIEM | Security Lake | Log Analytics | Log sinks | Sentinel |
| Compliance evidence | AWS Assurance, Audit Manager | Defender for Cloud regulatory compliance | Security Command Center compliance | Wiz frameworks |

Each cloud's spec (aws.md, azure.md, gcp.md) says how its native services are set up; the sections below cover the tools on top.

### 3.1 CNAPP

*A cloud-native application protection platform (CNAPP) checks cloud settings, workloads, data and code for risk in one place.*

- Wiz connects to each cloud read-only at org level, and scans Terraform in pull requests as well as what’s running.
- It also covers data security posture management (DSPM), finding where sensitive data actually sits and checking it against its data class.
- Its findings map to the guardrail IDs, so one control reads the same in Wiz as in the catalogue. Wiz CI/CD policies scan every pull request in this repo and in team repos, first in audit mode, then in block mode once the false positives are tuned out.
- Native security services stay on for depth: Security Hub, Defender for Cloud and Security Command Center.
- Added in phase two, once the workflows are on.

Need: common. Fallback: the native security services above, with Prowler for cross-cloud posture checks.

Done when: Wiz sees every account, subscription and project, and flags an insecure pull request before it merges.

### 3.2 SIEM

*A security information and event management (SIEM) tool collects security logs in one place and raises alerts.*

- Microsoft Sentinel is the standard. It sits with Entra ID and Defender, which the bank already runs, and has connectors for AWS, GCP, Wiz and Palo Alto.
- AWS sends logs and findings through Security Lake in the open OCSF format, Azure through Log Analytics, and GCP through log sinks.
- Detection rules are kept as code alongside the landing zone.

Need: required. Splunk is the other common pick. Fallback: Security Lake with OpenSearch, or Wazuh.

Done when: Sentinel receives sign-ins, changes and findings from all three clouds.

### 3.3 EDR

*Endpoint detection and response (EDR) watches servers for attacks and can isolate one that’s compromised.*

- The Cortex XDR agent is baked into every approved machine image, and installed by Systems Manager in AWS, Azure Arc in Azure and VM Manager in GCP. Container hosts and Kubernetes nodes run it as a daemon set.
- A guardrail flags any server without a healthy agent, and alerts go to Sentinel.
- Cortex XDR keeps EDR with the same vendor as the firewalls. The CNAPP side of Cortex Cloud isn’t used; Wiz stays the CNAPP.

Need: required. CrowdStrike and Microsoft Defender for Endpoint are just as common. Fallback: Defender for Servers and GuardDuty runtime monitoring.

Done when: every running server in every cloud reports a healthy agent.

### 3.4 Vulnerabilities

- Qualys runs authenticated scans on every server, in every cloud and on-premises, and reports patch status against the Essential Eight. Its agent sits in the machine images alongside Cortex XDR.
- Wiz covers cloud and container vulnerabilities; Qualys is the system of record for server patching.
- Tenable is the alternative.

Need: required, for Essential Eight patching evidence. Fallback: Amazon Inspector, Defender vulnerability assessment and VM Manager.

Done when: every running server reports to Qualys, and critical findings past their patch window raise a ticket in ServiceNow.

### 3.5 AI agents

- One inventory of every AI agent across the three clouds: what it is, who owns it, which models and tools it uses, and what data it can reach.
- Each cloud’s own registry feeds it: AgentCore Agent Registry in AWS, Entra Agent ID in Azure, and Gemini Enterprise Agent Platform in GCP.
- Wiz finds agents and AI services that aren’t registered, and flags risky ones; the inventory itself lives in ServiceNow alongside the application records.
- An agent with no owner, or with access beyond its registered tools, raises a finding.

Need: common in 2027, as banks run more agents. Fallback: each cloud’s registry, exported to the bank’s asset register.

Done when: every agent in every cloud appears in one inventory with an owner, and an unregistered one is flagged within a day.

## 4. Access

### 4.1 PAM

*Privileged access management (PAM) controls, vaults and records admin access.*

- BeyondTrust vaults the break-glass credentials for each cloud, brokers admin access to servers and records every privileged session.
- Entra PIM still handles just-in-time admin roles in the clouds (see docs/spec/identity.md).
- CyberArk is the alternative if the bank already runs it.

Need: required. Fallback: Entra PIM, with Session Manager, Azure Bastion and IAP for server access, and break-glass keys in a sealed safe.

Done when: break-glass credentials sit only in the vault, and every server admin session is recorded.

### 4.2 Governance

- SailPoint grants membership of each team’s Entra groups with manager approval, reviews it every quarter, and removes leavers.
- Review results are kept as evidence for auditors.

Need: common. Fallback: Entra ID Governance access reviews.

Done when: the first quarterly review runs across every team group.

### 4.3 Secrets

- HashiCorp Vault Enterprise holds app secrets and issues short-lived credentials for databases and services, across all three clouds and on-premises. Enterprise adds replication to Melbourne, HSM-backed keys and a namespace per team.
- Pipelines and workloads sign in to Vault with their own identity (OIDC or cloud roles), never a stored token.
- Cloud-native secret stores are used only where a managed service needs one. OpenBao is the open-source fallback.

Need: common. Fallback: each cloud’s secret manager, or OpenBao.

Done when: no app reads a secret from code, config or a variable, only from Vault.

### 4.4 Private access

*Zero trust network access (ZTNA) lets a person reach one private app after checking who they are and their device, instead of putting them on the network through a VPN.*

- Palo Alto Prisma Access gives staff and contractors access to private apps in all three clouds and on-premises, app by app, with Entra ID sign-in and a device check.
- No app is reachable by being on the network alone, and admin access to servers still goes through BeyondTrust.
- It runs on the same Palo Alto platform and rule base as the firewalls.

Need: common, and replacing VPNs at most banks. Fallback: Entra Private Access, AWS Verified Access and Identity-Aware Proxy.

Done when: a staff member reaches a private app in each cloud without a VPN, and a non-compliant device is refused.

## 5. Data

### 5.1 Keys

*A hardware security module (HSM) is tamper-proof hardware that creates and holds encryption keys, so they can’t be copied out.*

- Thales Luna HSMs in the Sydney and Melbourne data centres hold the bank’s root keys.
- Thales CipherTrust Manager manages key lifecycle across all three clouds: creating, rotating and revoking.
- Restricted data uses keys held outside the cloud: AWS KMS External Key Store, Azure Managed HSM with keys brought from Thales, and Google Cloud External Key Manager.
- Other data classes use each cloud’s key service with customer-managed keys, rotated every year.

Need: required, since banks hold keys for payments and restricted data. Fallback: CloudHSM, Azure Managed HSM and Cloud HSM.

Done when: restricted data in every cloud is encrypted with a key that never leaves the bank’s HSMs, and revoking it blocks access.

### 5.2 Certificates

- Venafi, now part of CyberArk, keeps one inventory of every certificate across all three clouds and on-premises, and renews them automatically.
- Public certificates come from each cloud’s certificate service; private ones from AWS Private CA, chained to the bank’s root.
- Short-lived certificates are the default, so renewal never depends on a person.

Need: common. Fallback: each cloud’s certificate service, with cert-manager in Kubernetes.

Done when: every certificate is in the inventory, and none expires without being renewed.

### 5.3 Crypto readiness

*Post-quantum cryptography uses new algorithms that future quantum computers can’t break. ASD guidance is to stop using traditional asymmetric cryptography by the end of 2030.*

- Venafi and CipherTrust keep an inventory of where each algorithm and key is used, across certificates, keys, TLS endpoints and code.
- TLS 1.3 is the target everywhere, with hybrid post-quantum key exchange turned on where each cloud supports it.
- New long-lived data uses keys and algorithms that can be swapped without re-architecting, so the move is a configuration change.
- A transition plan, with dates by system, sits in docs/standards/keys-and-secrets.md and is reviewed yearly.

Need: common in 2027, and required before 2030. Fallback: each cloud’s key and certificate services, with Open Quantum Safe for testing.

Done when: the crypto inventory covers every cloud, and each critical system has a dated transition plan.

### 5.4 Backup

- Commvault backs up servers and databases across on-premises and all three clouds, with an immutable copy that admins can’t delete.
- Native backup services cover the managed services Commvault doesn’t reach, set out in each cloud spec.
- Restore tests run on a schedule for each recovery tier. Rubrik is the alternative.

Need: required, under APRA CPS 230. Fallback: AWS Backup, Azure Backup and Google Backup and DR, each with immutable vaults.

Done when: every critical app has a tested restore from the immutable copy.

## 6. Delivery

### 6.1 Terraform

- The free Terraform CLI runs in GitHub Actions, with state in each cloud’s own storage, locked and encrypted with bank-owned keys.
- HCP Terraform is the optional upgrade. It adds remote runs, a private module registry, drift detection, single sign-on with team permissions, audit logs, and run tasks that call Wiz.
- Its policy engine is also called Sentinel, and is unrelated to Microsoft Sentinel. Policy here stays in OPA and Checkov, so it works the same with or without the upgrade.
- OpenTofu is the fallback if Terraform licensing ever changes.

Done when: every layer plans and applies from GitHub Actions with remote, locked state.

### 6.2 Registry

- JFrog Artifactory is the master copy for container images, language packages and Terraform providers and modules, across all three clouds and on-premises.
- Each cloud’s native registry (ECR, Azure Container Registry and Artifact Registry) sits next to the clusters as a cache, for faster pulls and lower data costs. Teams never push to the native registries directly.
- Public sources are reached only through Artifactory’s mirrors, so every dependency is cached and checked.
- Images are scanned and signed before release, and clusters run only signed images.
- Replicas sit in Sydney and Melbourne, so a region outage doesn’t stop deploys.
- Managed Kubernetes in each cloud (EKS, AKS and GKE) is offered as a blueprint teams can request, pulling through its cloud’s cache.

Need: common. Fallback: each cloud’s registry with pull-through caches, or Harbor.

Done when: every image in a native registry traces back to Artifactory, nothing pulls from public sources directly, and an unsigned image is refused.

### 6.3 Code security

- GitHub Advanced Security runs code scanning, secret scanning with push protection, and dependency checks on every repo, including team repos made at vending.
- Findings block a merge at high severity and above.

Need: common. Fallback: Dependabot, Semgrep, Trivy and Gitleaks in the pipeline.

Done when: every repo in the organisation has it switched on, and a pushed secret is blocked.

### 6.4 Coding agents

- GitHub Copilot is the baseline for every engineer. It’s covered by the bank’s GitHub and Microsoft contracts and comes with IP indemnity.
- Claude Code is approved for agentic work, such as multi-step changes across a repo. It runs through Amazon Bedrock in Sydney, so code and prompts stay in Australia under the bank’s own account.
- Both run on enterprise plans with sign-in through Entra ID. Any other agent, such as Cursor, needs a security review first.
- Settings are managed centrally: approved MCP servers only, no access to secrets, and every session logged to Sentinel.
- Agents follow each repo’s AGENTS.md, open pull requests like anyone else, and never deploy; agent commits are labelled for review and audit.

Done when: every engineer’s agent signs in through Entra, uses central settings, and its sessions show up in Sentinel.

## 7. Operations

### 7.1 Observability

- Datadog is the standard for monitoring the platform and every app, across all three clouds. Native monitoring, such as CloudWatch, feeds into it.
- Datadog LLM Observability traces the AI agent apps: prompts, tool calls, cost and latency.
- Dashboards and alerts are kept as code. Security logs go to Sentinel, not Datadog.

Need: common. Dynatrace and Splunk are also common. Fallback: CloudWatch, Azure Monitor and Cloud Monitoring, or Grafana with OpenTelemetry.

Done when: every account, subscription and project reports to Datadog, and each team has a default dashboard.

### 7.2 Cost

- Cloudability reads the cost and usage exports from each cloud, split by the mandatory tags.
- Native budgets still alert at account level.

Need: optional. Fallback: each cloud’s cost tools, or OpenCost for Kubernetes.

Done when: every team sees its spend across clouds in one view.
