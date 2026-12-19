# Decisions

One record per decision, cross-cloud first, then one folder per cloud. Records change only by pull request; a reversed decision gets a new record that supersedes the old one.

## Cross-cloud

| # | Decision | Area | Choice |
| --- | --- | --- | --- |
| 0001 | [Repo](0001-repo.md) | Platform | landing-zones |
| 0002 | [Monorepo](0002-monorepo.md) | Platform | One repo for all clouds |
| 0003 | [Clouds](0003-clouds.md) | Platform | AWS, Azure and GCP today |
| 0004 | [Regions](0004-regions.md) | Platform | Sydney, Melbourne, Singapore |
| 0005 | [Environments](0005-environments.md) | Platform | Sandbox, dev, test and prod |
| 0006 | [Landing zone code](0006-landing-zone-code.md) | Platform | Terraform, not OpenTofu |
| 0007 | [Layers](0007-layers.md) | Platform | Numbered 00 to 60 per cloud |
| 0008 | [Resilience](0008-resilience.md) | Platform | Three tiers: active-active across Sydney and Melbourne, warm standby in Melbourne, or restore from… |
| 0009 | [Cost](0009-cost.md) | Platform | Firewalls and NAT behind per-environment toggles |
| 0010 | [Network patterns](0010-network-patterns.md) | Platform | Centralised ingress, egress and east-west inspection as standard; exceptions such as direct ingress or… |
| 0011 | [Portability](0011-portability.md) | Platform | Workloads built to move between clouds: same blueprints, names and guardrails everywhere, containers and… |
| 0012 | [Identity](0012-identity.md) | Access | Microsoft Entra ID as the single identity provider; the identity team owns the tenant, the landing zone… |
| 0013 | [No click ops](0013-no-click-ops.md) | Access | Changes only through GitHub; people get read-only console access; only the deploy identity writes;… |
| 0014 | [Pipeline sign-in](0014-pipeline-sign-in.md) | Access | GitHub Actions signs in through OpenID Connect (OIDC), with no stored secrets |
| 0015 | [AI agents](0015-ai-agents.md) | Access | Every engineer works with an agent; agents use their own GitHub identity, open pull requests, never merge… |
| 0016 | [Offshore access](0016-offshore-access.md) | Access | Engineers in Bengaluru work on all code but never see production customer data |
| 0017 | [Intake](0017-intake.md) | Delivery | ServiceNow catalog items for Create, Modify and Decommission, or a pull request raised by hand |
| 0018 | [Placement](0018-placement.md) | Delivery | The cloud workload placement standard recommends the cloud and region; the platform team approves |
| 0019 | [Vending](0019-vending.md) | Delivery | Account, team repo, deploy role, read-only console access, guardrails and tags in one request |
| 0020 | [First tenant](0020-first-tenant.md) | Delivery | The AML agents, into AWS dev in Sydney |
| 0021 | [Team tooling](0021-team-tooling.md) | Delivery | Any infrastructure as code tool, Terraform recommended |
| 0022 | [Issues](0022-issues.md) | Delivery | Every change starts from an issue; vends use the ServiceNow pull request as the record |
| 0023 | [Build order](0023-build-order.md) | Delivery | Code first, workflows disabled; AWS, then Azure, then GCP |
| 0024 | [Starting point](0024-starting-point.md) | Delivery | Start fresh, borrowing only ideas from sdlc-template |
| 0025 | [Change records](0025-change-records.md) | Delivery | Every prod apply raises a standard change in ServiceNow, linked to its pull request |
| 0026 | [Deploy target](0026-deploy-target.md) | Delivery | Code only: validated and tested with mocked providers, never applied to a real cloud |
| 0027 | [Ownership](0027-ownership.md) | Governance | Platform team owns platform/ and modules/; security engineering approves policies/ and guardrails; product… |
| 0028 | [Standards](0028-standards.md) | Governance | Cloud standards in docs/standards/, policy copies in docs/policies/, enforced in policies/ |
| 0029 | [Brownfield](0029-brownfield.md) | Governance | Transitional area per cloud; guardrails in audit mode, then deny |
| 0030 | [Parked](0030-parked.md) | Governance | Developer portal. Tenant network patterns have since been picked up in aws/0020 |
| 0031 | [Guardrails](0031-guardrails.md) | Governance | One cloud-neutral catalogue, each control with an ID and a native build per cloud |
| 0032 | [Approved services](0032-approved-services.md) | Governance | Allow-list of cloud services, each risk-assessed before use |
| 0033 | [Key custody](0033-key-custody.md) | Governance | Customer-managed keys per account by default; restricted data on bank-held keys in Thales HSMs; secrets in… |
| 0034 | [Retention](0034-retention.md) | Governance | Logs and backups kept seven years, locked against deletion |
| 0035 | [Docs as source](0035-docs-as-source.md) | Governance | This doc until the first commit, then the repo’s docs (intent, decisions, specs, standards), changed only… |
| 0036 | [New services](0036-new-services.md) | Governance | Adopt the latest, previews included, with a fallback noted for each |
| 0037 | [NGFW](0037-ngfw.md) | Tooling | A switchable inspection slot in every hub: native firewall by default in the repo, Palo Alto as the bank’s… |
| 0038 | [Segmentation](0038-segmentation.md) | Tooling | Illumio in phase two for hybrid and brownfield servers; Akamai Guardicore as the alternative |
| 0039 | [CNAPP](0039-cnapp.md) | Tooling | Wiz across all three clouds in phase two, DSPM included, with native security services kept on |
| 0040 | [SIEM](0040-siem.md) | Tooling | Microsoft Sentinel for all three clouds and on-premises, detection rules as code |
| 0041 | [EDR](0041-edr.md) | Tooling | Palo Alto Cortex XDR on every server and container host |
| 0042 | [Vulnerabilities](0042-vulnerabilities.md) | Tooling | Qualys for server scanning and patch reporting; Tenable as the alternative |
| 0043 | [PAM](0043-pam.md) | Tooling | BeyondTrust for break-glass vaulting, server admin access and session recording; CyberArk as the alternative |
| 0044 | [Governance](0044-governance.md) | Tooling | SailPoint for group membership, access reviews and leavers |
| 0045 | [Secrets](0045-secrets.md) | Tooling | HashiCorp Vault Enterprise across clouds and on-premises |
| 0046 | [Keys](0046-keys.md) | Tooling | Thales Luna HSMs for root keys, CipherTrust Manager for key lifecycle; external keys for restricted data |
| 0047 | [Certificates](0047-certificates.md) | Tooling | Venafi, now part of CyberArk, for inventory and automatic renewal |
| 0048 | [Backup](0048-backup.md) | Tooling | Commvault with an immutable copy; Rubrik as the alternative |
| 0049 | [Terraform edition](0049-terraform-edition.md) | Tooling | Free CLI in GitHub Actions; HCP Terraform as an optional upgrade |
| 0050 | [Registry](0050-registry.md) | Tooling | JFrog Artifactory as the master copy, native registries as caches near clusters; managed Kubernetes per… |
| 0051 | [Code security](0051-code-security.md) | Tooling | GitHub Advanced Security on every repo |
| 0052 | [Coding agents](0052-coding-agents.md) | Tooling | GitHub Copilot as the baseline; Claude Code through Bedrock in Sydney for agentic work; central settings… |
| 0053 | [Observability](0053-observability.md) | Tooling | Datadog for the platform and every app, fed by native monitoring |
| 0054 | [Cost](0054-cost.md) | Tooling | Apptio Cloudability, with native budgets per account |
| 0055 | [Private access](0055-private-access.md) | Tooling | Palo Alto Prisma Access for staff access to private apps, app by app; no VPN |
| 0056 | [AI agent inventory](0056-ai-agent-inventory.md) | Tooling | One inventory in ServiceNow, fed by each cloud’s agent registry, with Wiz finding unregistered agents |
| 0057 | [Crypto readiness](0057-crypto-readiness.md) | Tooling | Crypto inventory, TLS 1.3 with hybrid post-quantum key exchange where supported, and a dated transition plan |
| 0058 | [Tool hooks from one catalogue](0058-tool-hooks.md) | Tooling | Vendor connectors and server agents from policies/tooling, checked by scripts/check-capabilities.py |
| 0059 | [Apply the plan that was approved](0059-apply-approved-plan.md) | Delivery | Plan read-only, approve, apply that same plan; new tenant accounts first |

## AWS

| # | Decision | Area | Choice |
| --- | --- | --- | --- |
| 0001 | [Base](aws/0001-base.md) | AWS | Control Tower landing zone 4.0 |
| 0002 | [Vending](aws/0002-vending.md) | AWS | Built in this repo, patterned on Account Factory for Terraform (AFT) |
| 0003 | [Org structure](aws/0003-org-structure.md) | AWS | Security, Infrastructure and Workloads (Prod, NonProd), plus Sandbox, Policy Staging, Exceptions,… |
| 0004 | [Security admin](aws/0004-security-admin.md) | AWS | sec-security-tooling as the one delegated admin for every security service, Firewall Manager included |
| 0005 | [Policy testing](aws/0005-policy-testing.md) | AWS | Policy Staging OU in the main org, no separate staging org |
| 0006 | [Core network](aws/0006-core-network.md) | AWS | Cloud WAN, with Transit Gateway only where a region needs local routing |
| 0007 | [Network testing](aws/0007-network-testing.md) | AWS | Non-prod Cloud WAN segment, no separate non-prod network account |
| 0008 | [Ingress](aws/0008-ingress.md) | AWS | CloudFront with cross-account VPC origins |
| 0009 | [Multicloud links](aws/0009-multicloud-links.md) | AWS | AWS Interconnect – multicloud, VPN as fallback |
| 0010 | [Identity](aws/0010-identity.md) | AWS | IAM Identity Center and Managed Microsoft AD in infra-identity |
| 0011 | [Root access](aws/0011-root-access.md) | AWS | Centralised root access management |
| 0012 | [Account defaults](aws/0012-account-defaults.md) | AWS | Declarative policies at the root; default VPCs deleted at vending |
| 0013 | [Hub firewall ownership](aws/0013-hub-firewall.md) | AWS | Terraform owns the hub firewall; Firewall Manager owns WAF, Shield, security group and DNS Firewall policies |
| 0014 | [Interconnect - multicloud in code](aws/0014-interconnect-multicloud.md) | AWS | DX gateway and hybrid segment in code; the interconnect is ordered outside Terraform for now |
| 0015 | [Account vending without AFT](aws/0015-vending.md) | AWS | Accounts created in registered OUs and auto-enrolled; AFT 1.25.0 as reference only |
| 0016 | [AI previews and their fallbacks](aws/0016-ai-preview-fallbacks.md) | AWS | Application inference profiles and per-agent roles until Bedrock Gateway and IAM for agents land in the provider |
| 0017 | [Controls that live outside Terraform](aws/0017-commercial-and-manual-controls.md) | AWS | Support, Savings Plans, Security Incident Response and circuit orders set up by hand and recorded |
| 0018 | [Audit Manager off by default](aws/0018-audit-manager-closed.md) | AWS | Closed to new accounts since 30 April 2026; on only where the bank already uses it |
| 0019 | [Cost exports keep S3-managed encryption](aws/0019-cost-export-encryption.md) | AWS | AWS writes exports that way; billing data only, reviewed yearly |
| 0020 | [Team VPCs from the request form](aws/0020-team-vpc.md) | AWS | Optional private VPC per account from IPAM, on Cloud WAN, with no internet; off by default |

## Azure

| # | Decision | Area | Choice |
| --- | --- | --- | --- |
| 0001 | [Base](azure/0001-base.md) | Azure | Terraform Azure Verified Modules for Platform Landing Zone (ALZ) and the Azure Landing Zones Library |
| 0002 | [Vending](azure/0002-vending.md) | Azure | Microsoft’s subscription vending module, run by GitHub Actions |
| 0003 | [Org structure](azure/0003-org-structure.md) | Azure | Standard ALZ hierarchy with the Security management group, plus Transitional |
| 0004 | [Policy testing](azure/0004-policy-testing.md) | Azure | Canary copy of the hierarchy in the same tenant |
| 0005 | [Core network](azure/0005-core-network.md) | Azure | Virtual WAN with a secured hub per region |
| 0006 | [Inspection](azure/0006-inspection.md) | Azure | Azure Firewall Premium by default, Palo Alto Cloud NGFW as the bank’s choice, through routing intent |
| 0007 | [IP addresses](azure/0007-ip-addresses.md) | Azure | Azure Virtual Network Manager IPAM pools |
| 0008 | [Ingress](azure/0008-ingress.md) | Azure | Front Door Premium with WAF and Private Link origins |
| 0009 | [Logging](azure/0009-logging.md) | Azure | One operations workspace in Management, a Sentinel workspace in Security |
| 0010 | [Monitoring](azure/0010-monitoring.md) | Azure | Azure Monitor Baseline Alerts through policy |
| 0011 | [AI](azure/0011-ai.md) | Azure | Microsoft Foundry in team subscriptions, a shared AI gateway on API Management, regional model deployments… |
| 0012 | [Hierarchy first, ALZ policy later](azure/0012-hierarchy-then-policy.md) | Azure | Management groups in 10-org, ALZ archetypes in 40-security, strays land in Decommissioned |
| 0013 | [Entra Agent ID through msgraph](azure/0013-agent-id-via-graph.md) | Azure | One blueprint per app and one Agent ID per agent, trusting only the runtime managed identity |
| 0014 | [Native resources where AVM needs azurerm 4.x](azure/0014-native-over-avm-on-azurerm4.md) | Azure | Logging and Virtual WAN built natively on azurerm 5.x until the AVM patterns catch up |
| 0015 | [AI gateway placement and approved models](azure/0015-ai-gateway-and-models.md) | Azure | Gateway in 50-network Sydney; regional models only, enforced by GR-13; model list superseded by 0018 |
| 0016 | [AMBA from the library, Datadog through Event Hubs](azure/0016-operations-feed.md) | Azure | bank-amba architecture, one action group, no Datadog keys in Azure |
| 0017 | [Bank controls done by hand](azure/0017-manual-bank-controls.md) | Azure | Agreement and reservations, HSM ceremony and Thales import, DR test runs |
| 0018 | [Move to gpt-5.6-sol in Australia East](azure/0018-approved-models.md) | Azure | gpt-5.6-sol and text-embedding-3-large, regional, Sydney only |
| 0019 | [Platform stores behind private endpoints](azure/0019-private-platform-stores.md) | Azure | A management network per region for endpoints and runners; named addresses for the first build only |

## GCP

| # | Decision | Area | Choice |
| --- | --- | --- | --- |
| 0001 | [Base](gcp/0001-base.md) | GCP | Google’s enterprise foundations blueprint as the reference, built from Cloud Foundation Toolkit and Fabric… |
| 0002 | [Vending](gcp/0002-vending.md) | GCP | Google’s project factory module, run by GitHub Actions |
| 0003 | [Org structure](gcp/0003-org-structure.md) | GCP | Bootstrap, Common, Network and environment folders, plus Sandbox, Policy Staging, Transitional and… |
| 0004 | [Policy testing](gcp/0004-policy-testing.md) | GCP | Organization policies in dry-run on the Policy Staging folder |
| 0005 | [Identity](gcp/0005-identity.md) | GCP | Cloud Identity federated with Entra and provisioned by SCIM; Workload Identity Federation for pipelines |
| 0006 | [Core network](gcp/0006-core-network.md) | GCP | Network Connectivity Center hub with a Shared VPC spoke per environment |
| 0007 | [Inspection](gcp/0007-inspection.md) | GCP | Cloud NGFW Enterprise by default, Palo Alto VM-Series as the bank’s choice |
| 0008 | [Ingress](gcp/0008-ingress.md) | GCP | Global external Application Load Balancer with Cloud Armor, reaching apps through Private Service Connect |
| 0009 | [Logging](gcp/0009-logging.md) | GCP | Org-level sinks to locked log buckets in sec-log-archive, exported to Sentinel |
| 0010 | [Data perimeter](gcp/0010-data-perimeter.md) | GCP | VPC Service Controls around projects that hold customer data |
| 0011 | [AI](gcp/0011-ai.md) | GCP | Agent Runtime with Agent Identity, Model Armor, an Apigee AI gateway, and regional endpoints only |
| 0012 | [Native resources for platform layers](gcp/0012-native-resources.md) | GCP | Native google resources for layers 00 to 60, Google's project factory for vending |
| 0013 | [AI gateway placement](gcp/0013-ai-gateway-placement.md) | GCP | Apigee gateway, Model Armor and Agent Gateway from the Sydney network layer; SCC AI protection by hand |
| 0014 | [Bank controls done by hand](gcp/0014-manual-bank-controls.md) | GCP | Agreement and CUDs, billing export switch, CA and Thales ceremonies, DR test runs |
| 0015 | [Approved models follow Australian processing](gcp/0015-approved-models.md) | GCP | gemini-3.5-flash only; no embeddings on GCP for now |
