# Decisions

Architecture decision records (ADRs): one short file per decision, in the compact [MADR](https://adr.github.io/madr/) style. Cross-cloud decisions sit at the top level, and each cloud has its own folder and numbering (`aws/0015`), matching `platform/<cloud>/` and its owners.

How they work:

- A record is Context, Risks, Decision, Rationale, Alternatives where there were real ones, Implications and Review. Older records leave out a heading they never had an answer for. Its status is under its title: Proposed, Accepted, Superseded or Withdrawn. Clouds and owner live in the table below.
- Records change only by pull request. A reversed decision gets a new record that supersedes the old one; the old one is marked Superseded and moves to an `archive/` folder beside it, so the history is kept.
- Wording fixes and new links are fine in place. A change of substance needs a new record.
- Start a new record from [template.md](template.md), take the next number in its folder, and add a row below. The format is the same in every repo, and [reef-architecture](https://github.com/euginevd/reef-architecture/blob/main/decisions/README.md#records-in-other-repos) explains it.

All records are dated 19 December 2026; a later record gives its date under its title.

| ID | Decision | Choice | Status | Clouds | Owner |
| --- | --- | --- | --- | --- | --- |
| 0001 | [Repo](0001-repo.md) | landing-zones | accepted | all | platform team |
| 0002 | [Monorepo](0002-monorepo.md) | One repo for all clouds | accepted | all | platform team |
| 0003 | [Clouds](0003-clouds.md) | AWS, Azure and GCP | accepted | all | cloud centre of excellence |
| 0004 | [Regions](0004-regions.md) | Sydney, Melbourne, Singapore | accepted | all | cloud centre of excellence |
| 0005 | [Environments](0005-environments.md) | Sandbox, dev, test, prod | accepted | all | platform team |
| 0006 | [Terraform](0006-terraform.md) | Terraform, not OpenTofu | accepted | all | platform team |
| 0007 | [Layers](0007-layers.md) | Numbered 00 to 60 per cloud | accepted | all | platform team |
| 0008 | [Resilience](0008-resilience.md) | Three recovery tiers | accepted | all | platform team |
| 0009 | [Cost toggles](0009-toggles.md) | Firewalls and NAT behind toggles | accepted | all | finops |
| 0010 | [Network patterns](0010-network.md) | Central inspection, exceptions by approval | accepted | all | network team |
| 0011 | [Portability](0011-portability.md) | Built to move between clouds | accepted | all | cloud centre of excellence |
| 0012 | [Identity](0012-identity.md) | Entra ID for everything | accepted | all | identity team |
| 0013 | [No click ops](0013-no-click-ops.md) | Changes only through GitHub | accepted | all | security engineering |
| 0014 | [Pipeline sign-in](0014-oidc.md) | OIDC, no stored secrets | accepted | all | security engineering |
| 0015 | [AI agents](0015-agents.md) | Agents open PRs, never merge | accepted | all | platform team |
| 0016 | [Offshore access](archive/0016-offshore.md) | Code yes, prod data no | superseded | all | security engineering |
| 0017 | [Intake](0017-intake.md) | ServiceNow or a pull request | accepted | all | platform team |
| 0018 | [Placement](0018-placement.md) | A standard recommends, the platform team approves | accepted | all | cloud centre of excellence |
| 0019 | [Vending](0019-vending.md) | Everything in one request | accepted | all | platform team |
| 0020 | [First tenant](0020-first-tenant.md) | AML agents in AWS dev | accepted | all | platform team |
| 0021 | [Team tooling](0021-team-iac.md) | Any IaC tool, Terraform recommended | accepted | all | platform team |
| 0022 | [Issues](0022-issues.md) | Every change starts from an issue | accepted | all | platform team |
| 0023 | [Build order](0023-build-order.md) | Code first, workflows off | accepted | all | platform team |
| 0024 | [Starting point](0024-template.md) | Fresh start, ideas from sdlc-template | accepted | all | platform team |
| 0025 | [Change records](0025-change-records.md) | A ServiceNow change per prod apply | accepted | all | platform team |
| 0026 | [Deploy target](0026-code-only.md) | Code only, never applied | accepted | all | platform team |
| 0027 | [Ownership](0027-ownership.md) | CODEOWNERS per area | accepted | all | platform team |
| 0028 | [Standards](archive/0028-standards.md) | Standards next to the code | superseded | all | security engineering |
| 0029 | [Brownfield](0029-brownfield.md) | Transitional area, audit then deny | accepted | all | platform team |
| 0030 | [Parked](0030-parked.md) | Developer portal parked | accepted, partly superseded | all | platform team |
| 0031 | [Guardrails](0031-guardrails.md) | One catalogue, native per cloud | accepted | all | security engineering |
| 0032 | [Approved services](0032-services.md) | Allow-list of services | accepted | all | security engineering |
| 0033 | [Key custody](0033-custody.md) | Group keys for restricted data | accepted | all | security engineering |
| 0034 | [Retention](0034-retention.md) | Seven years, locked | accepted, partly superseded | all | security engineering |
| 0035 | [Docs as source](0035-docs.md) | The repo's docs are the source | accepted | all | platform team |
| 0036 | [New services](0036-previews.md) | Latest, with a fallback for previews | accepted | all | cloud centre of excellence |
| 0037 | [NGFW](0037-ngfw.md) | Switchable slot, Palo Alto for the group | accepted | all | security engineering |
| 0038 | [Segmentation](0038-segmentation.md) | Illumio in phase two | accepted | all | security engineering |
| 0039 | [CNAPP](0039-cnapp.md) | Wiz in phase two | accepted | all | security engineering |
| 0040 | [SIEM](0040-siem.md) | Microsoft Sentinel | accepted | all | security engineering |
| 0041 | [EDR](0041-edr.md) | Palo Alto Cortex XDR | accepted | all | security engineering |
| 0042 | [Vulnerabilities](0042-vulnerabilities.md) | Qualys | accepted | all | security engineering |
| 0043 | [PAM](archive/0043-pam.md) | BeyondTrust | superseded by 0061 | all | security engineering |
| 0044 | [Identity governance](0044-iga.md) | SailPoint | accepted | all | identity team |
| 0045 | [Secrets](archive/0045-secrets.md) | HashiCorp Vault Enterprise | superseded by 0062 | all | security engineering |
| 0046 | [Keys](0046-hsm.md) | Thales Luna and CipherTrust | accepted, partly superseded | all | security engineering |
| 0047 | [Certificates](0047-certificates.md) | Venafi | accepted | all | security engineering |
| 0048 | [Backup](0048-backup.md) | Commvault | accepted | all | platform team |
| 0049 | [Terraform edition](0049-edition.md) | Free CLI in GitHub Actions | accepted | all | platform team |
| 0050 | [Registry](0050-registry.md) | JFrog Artifactory | accepted | all | platform team |
| 0051 | [Code security](0051-code-scanning.md) | GitHub Advanced Security | accepted | all | security engineering |
| 0052 | [Coding agents (first version)](archive/0052-coding-agents.md) | Copilot, and Claude Code via Bedrock | superseded | all | security engineering |
| 0053 | [Observability](0053-observability.md) | Datadog | accepted | all | platform team |
| 0054 | [Cost](0054-finops.md) | Apptio Cloudability | accepted | all | finops |
| 0055 | [Private access](archive/0055-zero-trust.md) | Prisma Access, no VPN | withdrawn | all | security engineering |
| 0056 | [AI agent inventory](0056-agent-inventory.md) | ServiceNow, fed by each cloud | accepted | all | security engineering |
| 0057 | [Crypto readiness](0057-post-quantum.md) | Inventory, hybrid PQC, dated plan | accepted | all | security engineering |
| 0058 | [Tool connectors](0058-connectors.md) | One connector catalogue | accepted | all | security engineering |
| 0059 | [Apply the approved plan](0059-apply.md) | Apply the plan that was approved | accepted | all | platform team |
| 0060 | [App codes and tags](0060-appcode.md) | Four-letter app codes, six mandatory tags, a short request form | accepted, partly superseded | all | platform team |
| 0061 | [PAM](0061-pam.md) | CyberArk | accepted, partly superseded | all | security engineering |
| 0062 | [Secrets](0062-secrets.md) | CyberArk, synced into each cloud's store | accepted | all | security engineering |
| 0063 | [WAF and DDoS](0063-waf-ddos.md) | Cloudflare in front of all three clouds | accepted | all | network team |
| 0064 | [Data loss prevention](0064-dlp.md) | Microsoft Purview | accepted | all | security engineering |
| 0065 | [ITSM](0065-itsm.md) | ServiceNow for service management, CMDB and risk | accepted | all | security engineering |
| 0066 | [Log retention](0066-log-retention.md) | Seven years locked in the archives, one year searchable | accepted | all | security engineering |
| 0067 | [Team repo names](0067-team-repo-names.md) | A request can name a repo the team already has | accepted | aws | platform team |
| 0068 | [Company code](0068-company.md) | A company on every request, tag and cost report | accepted, partly superseded | all | platform team |
| 0069 | [Company keys](0069-company-keys.md) | One key area per company | accepted | all | security engineering |
| 0070 | [One platform for the group](0070-group.md) | Reef Financial Group, three companies, one landing zone | accepted | all | cloud centre of excellence |
| 0071 | [Important tier](0071-important-tier.md) | Standby when asked; amla and tcla in Sydney only, accepted risk | accepted | all | technology risk |
| 0072 | [ASD Essentials](0072-asd-essentials.md) | Replaces the Essential Eight, no maturity target | accepted | all | security engineering |
| 0073 | [Platform team](0073-platform-team.md) | About 20 engineers for three clouds | accepted | all | cloud centre of excellence |
| 0074 | [Solo Sensitive merges](0074-solo-sensitive-merges.md) | The owner may tell an agent to merge a named Sensitive PR while the repo has one maintainer | accepted | all | platform SRE |
| 0075 | [Detections as code](0075-detections-as-code.md) | Sentinel rules as YAML in detections/, each with samples that must and mustn't fire | accepted | all | security operations |
| 0076 | [Evidence custody](0076-evidence-custody.md) | Signed manifests and a custody log for incident evidence, keys in sec-forensics | accepted | all | security engineering |
| 0077 | [Break-glass without PAM](0077-break-glass-without-pam.md) | Passkeys on hardware keys and sealed, split passwords in two dual-control safes; nothing in CyberArk | accepted | all | identity engineering |
| 0078 | [Clean recovery](0078-clean-recovery.md) | One empty, isolated recovery environment per cloud in Melbourne; restores from the central copy, just-in-time access | accepted | all | platform SRE |
| 0079 | [Readiness by tier](0079-readiness-by-tier.md) | Critical and important workloads registered with each cloud's readiness view, with a detective check | accepted | all | platform team |
| 0080 | [Group policies](0080-group-policies.md) | Link to the group's policies, risks and rules in reef-architecture, and keep no copy; cloud standards stay next to the code | accepted | all | security engineering |
| 0081 | [Overseas access](0081-overseas-access.md) | Code yes, Confidential and Restricted data no; the platform's own designs are Internal | accepted | all | security engineering |
| 0082 | [Evidence signing](0082-evidence-signing.md) | Two signatures on evidence by the end of 2028, ML-DSA-87 only after 2030. Adds to 0076 and 0057 | accepted | all | security engineering |
| 0083 | [Confidential data residency](0083-confidential-residency.md) | GR-08 keeps Confidential data in Sydney and Melbourne too. Adds to 0004 and 0081 | accepted | all | data governance |
| 0084 | [Singapore's logs](0084-singapore-logs.md) | No log store in Singapore: its logs land in Sydney. Closes 0083's open point, and adds to aws/0024 and 0066 | accepted | aws | security engineering |
| 0085 | [Group apps](0085-group-apps.md) | The group can own an app. Partly supersedes 0068 | accepted | all | platform team |
| 0086 | [Coding agents](0086-coding-agents.md) | Copilot, and Claude Code on Claude Enterprise, with Bedrock for payments and data that stays in Australia. Supersedes 0052 | accepted | all | security engineering |
| aws/0001 | [Base](aws/0001-base.md) | Control Tower 4.0 | accepted | aws | platform team |
| aws/0002 | [Vending (first version)](aws/archive/0002-vending-aft.md) | Patterned on AFT | superseded | aws | platform team |
| aws/0003 | [Org structure](aws/0003-org.md) | Security, Infrastructure, Workloads and more | accepted | aws | platform team |
| aws/0004 | [Security admin](aws/0004-security-admin.md) | One delegated admin | accepted | aws | security engineering |
| aws/0005 | [Policy testing](aws/0005-policy-testing.md) | Policy Staging OU | accepted | aws | security engineering |
| aws/0006 | [Core network](aws/0006-network.md) | Cloud WAN | accepted | aws | network team |
| aws/0007 | [Network testing](aws/0007-network-testing.md) | Non-prod segment | accepted | aws | network team |
| aws/0008 | [Ingress](aws/0008-ingress.md) | CloudFront with VPC origins | accepted | aws | network team |
| aws/0009 | [Multicloud links](aws/0009-multicloud.md) | Interconnect, VPN fallback | accepted | aws | network team |
| aws/0010 | [Identity](aws/0010-identity.md) | Identity Center in infra-identity | accepted | aws | identity team |
| aws/0011 | [Root access](aws/0011-root.md) | Centralised root access | accepted | aws | security engineering |
| aws/0012 | [Account defaults](aws/0012-defaults.md) | Locked down from creation | accepted | aws | security engineering |
| aws/0013 | [Hub firewall](aws/0013-firewall.md) | Terraform owns the hub firewall | accepted | aws | network team |
| aws/0014 | [Interconnect in code](aws/0014-interconnect.md) | Gateway and segment in code, order by hand | accepted | aws | network team |
| aws/0015 | [Vending](aws/0015-vending.md) | Built in the repo, no AFT | accepted | aws | platform team |
| aws/0016 | [AI previews](aws/0016-ai-previews.md) | Fallbacks until the provider catches up | accepted, partly superseded | aws | platform team |
| aws/0017 | [Manual controls](aws/0017-manual.md) | Commercial and one-off items by hand | accepted, partly superseded | aws | platform team |
| aws/0018 | [Audit Manager](aws/0018-audit-manager.md) | Off unless already in use | accepted | aws | security engineering |
| aws/0019 | [Cost exports](aws/0019-cost-exports.md) | S3-managed keys, reviewed yearly | accepted | aws | finops |
| aws/0020 | [Team VPCs](aws/0020-team-vpc.md) | Optional private VPC per account | accepted, partly superseded | aws | network team |
| aws/0021 | [App roles](aws/0021-app-roles.md) | Team repos make their own roles inside a vended boundary | accepted | aws | security engineering |
| aws/0022 | [Role guardrails](aws/0022-role-guardrails.md) | Pull request check, module, deploy role policy and SCP | accepted | aws | security engineering |
| aws/0023 | [Gateway policy engine, Transaction Search and evaluation judges](aws/0023-agent-gateway-policy-and-traces.md) | Platform-owned Cedar engine on the tools gateway, spans to `aws/spans`, evaluation roles past the endpoint rule | accepted, partly superseded | aws | ai platform |
| aws/0024 | [Security Lake](aws/0024-security-lake.md) | One normalised OCSF feed for AWS, one year | accepted | aws | security engineering |
| aws/0025 | [Models approved by exact version](aws/0025-exact-model-versions.md) | Claude 5.5 and Titan Text Embeddings V2, no wildcards | accepted | aws | ai platform |
| aws/0026 | [Teams make their own model profiles](aws/0026-team-model-profiles.md) | One per model, cost tags enforced in IAM, name checked on the plan | accepted | aws | ai platform |
| aws/0027 | [Inspect inside a segment](aws/0027-inspect-inside-segments.md) | Accounts in one segment meet only through the firewall | accepted | aws | network team |
| aws/0028 | [Company perimeter](aws/0028-company-perimeter.md) | One RCP per company on its Restricted accounts | accepted | aws | security engineering |
| aws/0029 | [What app teams get](aws/0029-services-for-app-teams.md) | Services, key policy, endpoints and API logging for every tenant | accepted | aws | platform team |
| aws/0030 | [AI spending cap](aws/0030-ai-spending-cap.md) | The kill switch goes on at 100% of the budget; a person approves in prod | accepted | aws | ai platform |
| aws/0031 | [AI in web apps](aws/0031-web-app-ai.md) | An optional part of the web app blueprint, no chatbot blueprint | accepted | aws | ai platform |
| aws/0032 | [Web app database](aws/0032-web-app-database.md) | Optional RDS for PostgreSQL, built by vending | accepted | aws | platform team |
| aws/0033 | [Approved way out](aws/0033-approved-egress.md) | Named destinations through the hub firewall, per app. Partly supersedes aws/0020 | accepted | aws | network team |
| aws/0034 | [On-premises to apps](aws/0034-on-premises-to-apps.md) | 443 from on-premises, only to apps that ask | accepted | aws | network team |
| azure/0001 | [Base](azure/0001-base.md) | AVM for Platform Landing Zone | accepted, partly superseded | azure | platform team |
| azure/0002 | [Vending](azure/0002-vending.md) | Subscription vending module | accepted | azure | platform team |
| azure/0003 | [Org structure](azure/0003-org.md) | ALZ hierarchy | accepted | azure | platform team |
| azure/0004 | [Policy testing](azure/0004-policy-testing.md) | Canary hierarchy | accepted | azure | security engineering |
| azure/0005 | [Core network](azure/0005-network.md) | Virtual WAN | accepted | azure | network team |
| azure/0006 | [Inspection](azure/0006-inspection.md) | Azure Firewall or Palo Alto | accepted | azure | network team |
| azure/0007 | [IP addresses](azure/0007-ipam.md) | AVNM IPAM pools | accepted | azure | network team |
| azure/0008 | [Ingress](azure/0008-ingress.md) | Front Door Premium | accepted | azure | network team |
| azure/0009 | [Logging](azure/0009-logging.md) | Two workspaces | accepted | azure | security engineering |
| azure/0010 | [Monitoring](azure/0010-monitoring.md) | AMBA through policy | accepted | azure | platform team |
| azure/0011 | [AI](azure/0011-ai.md) | Foundry and a shared gateway | accepted | azure | platform team |
| azure/0012 | [Hierarchy then policy](azure/0012-hierarchy.md) | Groups in 10-org, policy in 40-security | accepted | azure | platform team |
| azure/0013 | [Agent ID](azure/0013-agent-id.md) | Agent ID through msgraph | accepted | azure | identity team |
| azure/0014 | [Native resources](azure/0014-native.md) | Native azurerm 5.x where AVM lags | accepted | azure | platform team |
| azure/0015 | [AI gateway](azure/0015-ai-gateway.md) | Gateway in the Sydney network layer | accepted, partly superseded | azure | platform team |
| azure/0016 | [Operations feed](azure/0016-operations.md) | AMBA from the library, Datadog via Event Hubs | accepted | azure | platform team |
| azure/0017 | [Manual controls](azure/0017-manual.md) | Contracts, HSM ceremony and DR tests by hand | accepted | azure | security engineering |
| azure/0018 | [Approved models](azure/0018-models.md) | gpt-5.6-sol in Australia East | accepted | azure | security engineering |
| azure/0019 | [Private platform stores](azure/0019-private-stores.md) | Private endpoints, runners inside | accepted | azure | platform team |
| azure/0020 | [Least-privilege deploy identity](azure/0020-deploy-rights.md) | No Owner for the pipeline; CSPM set in code | accepted | azure | security engineering |
| azure/0021 | [Activity logs to Sentinel](azure/0021-activity-logs.md) | Every subscription to Sentinel, exported to the archive, Sentinel data lake | accepted | azure | security engineering |
| gcp/0001 | [Base](gcp/0001-base.md) | Enterprise foundations blueprint as reference | accepted, partly superseded | gcp | platform team |
| gcp/0002 | [Vending](gcp/0002-vending.md) | Project factory | accepted | gcp | platform team |
| gcp/0003 | [Org structure](gcp/0003-org.md) | Blueprint folders | accepted | gcp | platform team |
| gcp/0004 | [Policy testing](gcp/0004-policy-testing.md) | Dry-run on Policy Staging | accepted | gcp | security engineering |
| gcp/0005 | [Identity](gcp/0005-identity.md) | Cloud Identity from Entra | accepted | gcp | identity team |
| gcp/0006 | [Core network](gcp/0006-network.md) | NCC hub, Shared VPC spokes | accepted | gcp | network team |
| gcp/0007 | [Inspection](gcp/0007-inspection.md) | Cloud NGFW or Palo Alto | accepted | gcp | network team |
| gcp/0008 | [Ingress](gcp/0008-ingress.md) | Global load balancer with Cloud Armor | accepted | gcp | network team |
| gcp/0009 | [Logging](gcp/0009-logging.md) | Org sinks to locked buckets | accepted | gcp | security engineering |
| gcp/0010 | [Data perimeter](gcp/0010-perimeter.md) | VPC Service Controls | accepted | gcp | security engineering |
| gcp/0011 | [AI](gcp/0011-ai.md) | Agent Runtime and an Apigee gateway | accepted | gcp | platform team |
| gcp/0012 | [Native resources](gcp/0012-native.md) | Native resources, project factory for vending | accepted | gcp | platform team |
| gcp/0013 | [AI gateway](gcp/0013-ai-gateway.md) | Gateway in the Sydney network layer | accepted | gcp | platform team |
| gcp/0014 | [Manual controls](gcp/0014-manual.md) | Contracts, ceremonies and DR tests by hand | accepted | gcp | security engineering |
| gcp/0015 | [Approved models](gcp/0015-models.md) | gemini-3.5-flash only | accepted | gcp | security engineering |
