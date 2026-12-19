# Decisions

Architecture decision records (ADRs): one short file per decision, in the compact [MADR](https://adr.github.io/madr/) style. Cross-cloud decisions sit at the top level, and each cloud has its own folder and numbering (`aws/0015`), matching `platform/<cloud>/` and its owners.

How they work:

- Each record has front matter (status, date, owner, clouds, and supersedes or superseded-by where it applies), then Context, Decision, Consequences, and Alternatives where there were real ones.
- Records change only by pull request. A reversed decision gets a new record that supersedes the old one; the old one stays, marked superseded, so the history is kept.
- Wording fixes and new links are fine in place. A change of substance needs a new record.
- Start a new record from [template.md](template.md), take the next number in its folder, and add a row below.

All records are dated 19 December 2026 unless their front matter says otherwise.

| ID | Decision | Choice | Status | Clouds |
| --- | --- | --- | --- | --- |
| 0001 | [Repo](0001-repo.md) | landing-zones | accepted | all |
| 0002 | [Monorepo](0002-monorepo.md) | One repo for all clouds | accepted | all |
| 0003 | [Clouds](0003-clouds.md) | AWS, Azure and GCP | accepted | all |
| 0004 | [Regions](0004-regions.md) | Sydney, Melbourne, Singapore | accepted | all |
| 0005 | [Environments](0005-environments.md) | Sandbox, dev, test, prod | accepted | all |
| 0006 | [Terraform](0006-terraform.md) | Terraform, not OpenTofu | accepted | all |
| 0007 | [Layers](0007-layers.md) | Numbered 00 to 60 per cloud | accepted | all |
| 0008 | [Resilience](0008-resilience.md) | Three recovery tiers | accepted | all |
| 0009 | [Cost toggles](0009-toggles.md) | Firewalls and NAT behind toggles | accepted | all |
| 0010 | [Network patterns](0010-network.md) | Central inspection, exceptions by approval | accepted | all |
| 0011 | [Portability](0011-portability.md) | Built to move between clouds | accepted | all |
| 0012 | [Identity](0012-identity.md) | Entra ID for everything | accepted | all |
| 0013 | [No click ops](0013-no-click-ops.md) | Changes only through GitHub | accepted | all |
| 0014 | [Pipeline sign-in](0014-oidc.md) | OIDC, no stored secrets | accepted | all |
| 0015 | [AI agents](0015-agents.md) | Agents open PRs, never merge | accepted | all |
| 0016 | [Offshore access](0016-offshore.md) | Code yes, prod data no | accepted | all |
| 0017 | [Intake](0017-intake.md) | ServiceNow or a pull request | accepted | all |
| 0018 | [Placement](0018-placement.md) | A standard recommends, the platform team approves | accepted | all |
| 0019 | [Vending](0019-vending.md) | Everything in one request | accepted | all |
| 0020 | [First tenant](0020-first-tenant.md) | AML agents in AWS dev | accepted | all |
| 0021 | [Team tooling](0021-team-iac.md) | Any IaC tool, Terraform recommended | accepted | all |
| 0022 | [Issues](0022-issues.md) | Every change starts from an issue | accepted | all |
| 0023 | [Build order](0023-build-order.md) | Code first, workflows off | accepted | all |
| 0024 | [Starting point](0024-template.md) | Fresh start, ideas from sdlc-template | accepted | all |
| 0025 | [Change records](0025-change-records.md) | A ServiceNow change per prod apply | accepted | all |
| 0026 | [Deploy target](0026-code-only.md) | Code only, never applied | accepted | all |
| 0027 | [Ownership](0027-ownership.md) | CODEOWNERS per area | accepted | all |
| 0028 | [Standards](0028-standards.md) | Standards next to the code | accepted | all |
| 0029 | [Brownfield](0029-brownfield.md) | Transitional area, audit then deny | accepted | all |
| 0030 | [Parked](0030-parked.md) | Developer portal parked | accepted, partly superseded | all |
| 0031 | [Guardrails](0031-guardrails.md) | One catalogue, native per cloud | accepted | all |
| 0032 | [Approved services](0032-services.md) | Allow-list of services | accepted | all |
| 0033 | [Key custody](0033-custody.md) | Bank keys for restricted data | accepted | all |
| 0034 | [Retention](0034-retention.md) | Seven years, locked | accepted | all |
| 0035 | [Docs as source](0035-docs.md) | The repo's docs are the source | accepted | all |
| 0036 | [New services](0036-previews.md) | Latest, with a fallback for previews | accepted | all |
| 0037 | [NGFW](0037-ngfw.md) | Switchable slot, Palo Alto for the bank | accepted | all |
| 0038 | [Segmentation](0038-segmentation.md) | Illumio in phase two | accepted | all |
| 0039 | [CNAPP](0039-cnapp.md) | Wiz in phase two | accepted | all |
| 0040 | [SIEM](0040-siem.md) | Microsoft Sentinel | accepted | all |
| 0041 | [EDR](0041-edr.md) | Palo Alto Cortex XDR | accepted | all |
| 0042 | [Vulnerabilities](0042-vulnerabilities.md) | Qualys | accepted | all |
| 0043 | [PAM](0043-pam.md) | BeyondTrust | accepted | all |
| 0044 | [Identity governance](0044-iga.md) | SailPoint | accepted | all |
| 0045 | [Secrets](0045-secrets.md) | HashiCorp Vault Enterprise | accepted | all |
| 0046 | [Keys](0046-hsm.md) | Thales Luna and CipherTrust | accepted | all |
| 0047 | [Certificates](0047-certificates.md) | Venafi | accepted | all |
| 0048 | [Backup](0048-backup.md) | Commvault | accepted | all |
| 0049 | [Terraform edition](0049-edition.md) | Free CLI in GitHub Actions | accepted | all |
| 0050 | [Registry](0050-registry.md) | JFrog Artifactory | accepted | all |
| 0051 | [Code security](0051-code-scanning.md) | GitHub Advanced Security | accepted | all |
| 0052 | [Coding agents](0052-coding-agents.md) | Copilot, and Claude Code via Bedrock | accepted | all |
| 0053 | [Observability](0053-observability.md) | Datadog | accepted | all |
| 0054 | [Cost](0054-finops.md) | Apptio Cloudability | accepted | all |
| 0055 | [Private access](0055-zero-trust.md) | Prisma Access, no VPN | accepted | all |
| 0056 | [AI agent inventory](0056-agent-inventory.md) | ServiceNow, fed by each cloud | accepted | all |
| 0057 | [Crypto readiness](0057-post-quantum.md) | Inventory, hybrid PQC, dated plan | accepted | all |
| 0058 | [Tool connectors](0058-connectors.md) | One connector catalogue | accepted | all |
| 0059 | [Apply the approved plan](0059-apply.md) | Apply the plan that was approved | accepted | all |
| aws/0001 | [Base](aws/0001-base.md) | Control Tower 4.0 | accepted | aws |
| aws/0002 | [Vending (first version)](aws/0002-vending-aft.md) | Patterned on AFT | superseded | aws |
| aws/0003 | [Org structure](aws/0003-org.md) | Security, Infrastructure, Workloads and more | accepted | aws |
| aws/0004 | [Security admin](aws/0004-security-admin.md) | One delegated admin | accepted | aws |
| aws/0005 | [Policy testing](aws/0005-policy-testing.md) | Policy Staging OU | accepted | aws |
| aws/0006 | [Core network](aws/0006-network.md) | Cloud WAN | accepted | aws |
| aws/0007 | [Network testing](aws/0007-network-testing.md) | Non-prod segment | accepted | aws |
| aws/0008 | [Ingress](aws/0008-ingress.md) | CloudFront with VPC origins | accepted | aws |
| aws/0009 | [Multicloud links](aws/0009-multicloud.md) | Interconnect, VPN fallback | accepted | aws |
| aws/0010 | [Identity](aws/0010-identity.md) | Identity Center in infra-identity | accepted | aws |
| aws/0011 | [Root access](aws/0011-root.md) | Centralised root access | accepted | aws |
| aws/0012 | [Account defaults](aws/0012-defaults.md) | Locked down from creation | accepted | aws |
| aws/0013 | [Hub firewall](aws/0013-firewall.md) | Terraform owns the hub firewall | accepted | aws |
| aws/0014 | [Interconnect in code](aws/0014-interconnect.md) | Gateway and segment in code, order by hand | accepted | aws |
| aws/0015 | [Vending](aws/0015-vending.md) | Built in the repo, no AFT | accepted | aws |
| aws/0016 | [AI previews](aws/0016-ai-previews.md) | Fallbacks until the provider catches up | accepted | aws |
| aws/0017 | [Manual controls](aws/0017-manual.md) | Commercial and one-off items by hand | accepted, partly superseded | aws |
| aws/0018 | [Audit Manager](aws/0018-audit-manager.md) | Off unless already in use | accepted | aws |
| aws/0019 | [Cost exports](aws/0019-cost-exports.md) | S3-managed keys, reviewed yearly | accepted | aws |
| aws/0020 | [Team VPCs](aws/0020-team-vpc.md) | Optional private VPC per account | accepted | aws |
| azure/0001 | [Base](azure/0001-base.md) | AVM for Platform Landing Zone | accepted, partly superseded | azure |
| azure/0002 | [Vending](azure/0002-vending.md) | Subscription vending module | accepted | azure |
| azure/0003 | [Org structure](azure/0003-org.md) | ALZ hierarchy | accepted | azure |
| azure/0004 | [Policy testing](azure/0004-policy-testing.md) | Canary hierarchy | accepted | azure |
| azure/0005 | [Core network](azure/0005-network.md) | Virtual WAN | accepted | azure |
| azure/0006 | [Inspection](azure/0006-inspection.md) | Azure Firewall or Palo Alto | accepted | azure |
| azure/0007 | [IP addresses](azure/0007-ipam.md) | AVNM IPAM pools | accepted | azure |
| azure/0008 | [Ingress](azure/0008-ingress.md) | Front Door Premium | accepted | azure |
| azure/0009 | [Logging](azure/0009-logging.md) | Two workspaces | accepted | azure |
| azure/0010 | [Monitoring](azure/0010-monitoring.md) | AMBA through policy | accepted | azure |
| azure/0011 | [AI](azure/0011-ai.md) | Foundry and a shared gateway | accepted | azure |
| azure/0012 | [Hierarchy then policy](azure/0012-hierarchy.md) | Groups in 10-org, policy in 40-security | accepted | azure |
| azure/0013 | [Agent ID](azure/0013-agent-id.md) | Agent ID through msgraph | accepted | azure |
| azure/0014 | [Native resources](azure/0014-native.md) | Native azurerm 5.x where AVM lags | accepted | azure |
| azure/0015 | [AI gateway](azure/0015-ai-gateway.md) | Gateway in the Sydney network layer | accepted, partly superseded | azure |
| azure/0016 | [Operations feed](azure/0016-operations.md) | AMBA from the library, Datadog via Event Hubs | accepted | azure |
| azure/0017 | [Manual controls](azure/0017-manual.md) | Contracts, HSM ceremony and DR tests by hand | accepted | azure |
| azure/0018 | [Approved models](azure/0018-models.md) | gpt-5.6-sol in Australia East | accepted | azure |
| azure/0019 | [Private platform stores](azure/0019-private-stores.md) | Private endpoints, runners inside | accepted | azure |
| gcp/0001 | [Base](gcp/0001-base.md) | Enterprise foundations blueprint as reference | accepted, partly superseded | gcp |
| gcp/0002 | [Vending](gcp/0002-vending.md) | Project factory | accepted | gcp |
| gcp/0003 | [Org structure](gcp/0003-org.md) | Blueprint folders | accepted | gcp |
| gcp/0004 | [Policy testing](gcp/0004-policy-testing.md) | Dry-run on Policy Staging | accepted | gcp |
| gcp/0005 | [Identity](gcp/0005-identity.md) | Cloud Identity from Entra | accepted | gcp |
| gcp/0006 | [Core network](gcp/0006-network.md) | NCC hub, Shared VPC spokes | accepted | gcp |
| gcp/0007 | [Inspection](gcp/0007-inspection.md) | Cloud NGFW or Palo Alto | accepted | gcp |
| gcp/0008 | [Ingress](gcp/0008-ingress.md) | Global load balancer with Cloud Armor | accepted | gcp |
| gcp/0009 | [Logging](gcp/0009-logging.md) | Org sinks to locked buckets | accepted | gcp |
| gcp/0010 | [Data perimeter](gcp/0010-perimeter.md) | VPC Service Controls | accepted | gcp |
| gcp/0011 | [AI](gcp/0011-ai.md) | Agent Runtime and an Apigee gateway | accepted | gcp |
| gcp/0012 | [Native resources](gcp/0012-native.md) | Native resources, project factory for vending | accepted | gcp |
| gcp/0013 | [AI gateway](gcp/0013-ai-gateway.md) | Gateway in the Sydney network layer | accepted | gcp |
| gcp/0014 | [Manual controls](gcp/0014-manual.md) | Contracts, ceremonies and DR tests by hand | accepted | gcp |
| gcp/0015 | [Approved models](gcp/0015-models.md) | gemini-3.5-flash only | accepted | gcp |
