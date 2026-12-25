# Changelog

One line per user-facing change, in [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) style, with [semantic versioning](https://semver.org/) for the repo as a whole. Tenants pin blueprints by commit SHA in `scripts/vend.py`, and [docs/compatibility.md](docs/compatibility.md) lists what each release was tested with.

This file keeps the current and previous year. Older years move to `docs/changelog/<year>.md`, linked at the bottom. Fuller notes go in each GitHub release.

## Unreleased

### Added
- A runbook for red teaming an AI agent, from scope to sign-off, for every company's agents (#354).
- On-premises networks can reach an AWS web app on 443 when its request has `onPrem: true`, and no other app (decision aws/0034).
- The AWS hub firewall passes team networks to the shared interface endpoints on 443. No rule did, so it would have dropped calls to Bedrock, Secrets Manager and the rest (decision aws/0027).
- arch-desk has a request and its dev, test and prod folders (`arch`), the first web app and the first app the group owns (#351).
- The group can own an app: `group` is a company a request can name (decision 0085, partly superseding 0068).
- Web apps on AWS can switch on AI: Claude through Bedrock in Sydney and Melbourne, approved models only (decision aws/0031).
- Web apps on AWS can ask for a managed PostgreSQL database (decision aws/0032).
- An approved way out: a web app's request can name destinations, Microsoft sign-in and GitHub so far, and the hub firewall passes only those (decision aws/0033, partly superseding aws/0020).
- Singapore's logs land in Sydney, and it has no log store of its own: flow logs and GuardDuty findings go straight there, and CloudWatch copies the rest (decision 0084).
- GR-08 keeps Confidential data in Sydney and Melbourne too, in the pipeline, AWS and Azure (decision 0083).
- A line under the README title says where this repo sits in the group, and every new team repo starts with one.
- The plan for post-quantum evidence signing: two signatures by the end of 2028, the new one only after 2030 (decision 0082).
- Staff overseas can't read Confidential data, and the shared platform's own designs are Internal (decision 0081, superseding 0016).
- The group's policies, risks, appetite, laws and regulator deadlines are linked from reef-architecture, and the copies here are gone (decision 0080, superseding 0028).
- The change form asks for an impact assessment: what depends on the guardrail or standard, up and down. It can't be sent without one (#326).
- REQ-11 in [requirements](docs/requirements.md): every account stays inside its monthly budget. The table is named the requirements traceability matrix, residual risk is defined, and only the architecture review board can allow an exception to a group principle, with an end date within 12 months, as in reef-architecture (#327).
- Resiliency in Azure is an approved service: the intent names each cloud's readiness view (decision 0079).
- The forensics group is `cld-security` in every cloud: Azure and Google Cloud evidence and signing rights moved from placeholder SOC and SecOps groups to it, matching AWS and the Sentinel alert (decision 0076).
- [First deploy checks](docs/runbooks/first-deploy-checks.md): every control only a live cloud can prove, by stage, each with how to check it and a result to record. New live-only steps go there instead of keeping their issue open.
- AWS logs and Defender alerts reach Sentinel: VPC flow logs and GuardDuty findings through Sentinel's AWS S3 connector (SQS per log type, an `OIDC_` role, CloudTrail opt-in), Defender XDR through its connector, and Defender for Cloud alerts and recommendations through continuous export, all off on AWS until `sentinel` and `guardduty_export` are set (#222).
- Sentinel rules as code in `detections/`, each with samples that must and mustn't fire, checked by `scripts/check-detections.py` and a `detections` workflow (off until switched on). New rules alert on a log source silent for an hour, Sentinel health failures, and a monthly canary event from each cloud; Sentinel health events are on (decision 0075, #224).
- Break-glass works with Entra and CyberArk both down (#221, decision 0077): Azure accounts sign in with passkeys (a hardware-key profile for the new `cld-break-glass` group), AWS break-glass users can do nothing without MFA, GCP super admins accept only hardware security keys, and keys, PINs and split passwords live in two dual-control safes. New [break-glass runbook](docs/runbooks/break-glass.md) with the quarterly test.
- Readiness checks by tier in every blueprint: critical and important workloads are registered with Resilience Hub, Resiliency in Azure or Backup and DR, with a detective check that flags a missed recovery point or a zone resilience gap (decision 0079).
- Chain of custody for incident evidence: `scripts/custody.py` hashes each item and signs its manifest with a forensics key in each cloud that only the forensics group can use, logs every hand-off, and `verify` fails after one changed byte. Reads of the evidence stores go to Sentinel, which alerts on a reader outside the forensics group.
- While the repo has one maintainer, the owner may tell an agent to merge a named Sensitive pull request once its required checks pass (decision 0074).
- The `vend` workflow is on, checking every request in a pull request and posting where it should run, and so is `sbom`, listing what the repo is built from on every merge.
- The `policy`, `security`, `codeql` and `workflows` checks are on for every pull request: OPA and Checkov, Trivy, Gitleaks and Semgrep, CodeQL, and actionlint with zizmor.
- The `terraform` workflow is on: fmt, validate, mocked tests and tflint on every pull request. A change to the check itself runs every folder.
- A test that a critical workload on a material provider is refused unless its request names an exit plan (CPS 230).
- [Context](docs/context.md) for the group and its three companies, the group's principles and AI policy in the intent, and [requirements](docs/requirements.md) REQ-01 to REQ-10 with evidence levels and service levels (decision 0070).
- Rules for AI data (prompts, memory, embeddings, evaluation sets) in the AI agent standard, and a yearly kill switch drill in its runbook.
- `expiry` on a temporary resource: a plan that keeps it past its date fails with GR-07.
- Google Cloud: Sensitive Data Protection profiles every bucket and BigQuery table in Sydney and Melbourne for customer data, reporting to Security Command Center.
- An Azure test for GR-12: Corp keeps the archetype that refuses public endpoints.
- The request schema refuses customer data that isn't `restricted`.
- AWS: AI calls stop when an account reaches its monthly budget, automatically outside prod and with a person's approval in prod (decision aws/0030).
- AWS: every tenant can use Aurora DSQL, Textract, Cognito and S3 Vectors; the workload key works for CloudWatch Logs and DSQL; API Gateway access logs, private APIs (`EXECUTE_API_ID`) and the plan role's state lock work in a new account (decision aws/0029, #273).
- Company split: `spec.company` and `spec.businessCapability` are required on every request, `company` is the seventh tag and a cost category (decision 0068), and each company has its own key area in all three clouds (decision 0069).
- AWS: traffic between accounts in the same segment goes through the inspection firewall (decision aws/0027), and one RCP per company keeps other companies' identities out of its Restricted accounts, off until `enforce_company_perimeter` is set (decision aws/0028).
- `spec.repo` in a request (AWS): the deploy role trusts a repo the team already has, and vending doesn't create one. amla uses `aml-agents` and tcla `travel-claims` (decision 0067).
- GR-13 plan check: a Bedrock application inference profile must be named `<app>-<env>-*` (decision aws/0026).
- The Companion project section links to aml-agents' enterprise view: both repos, what each owns and how each deploys.
- The platform overview's enterprise services show CyberArk for PAM and secrets (decision 0062), replacing the Vault card with ITSM: ServiceNow (decision 0065).
- Tenant `tcla`, the travel claims agents ([travel-claims](https://github.com/euginevd/travel-claims)): request and dev, test and prod folders on AWS (#271).
- README reshaped to the outline shared with aml-agents: the problem first, a worked vending example, a status and evidence section, a diagram library, and long tables folded away. `scripts/readme-counts.py` keeps the test counts current, and the policy tests fail when they drift.
- Azure activity logs from every subscription now go to the Sentinel workspace (ALZ `Deploy-AzActivity-Log` re-pointed), and a data export copies them to the seven-year archive; the Sentinel data lake is switched on by hand (decision azure/0021). Decision 0066 corrected to match.
- Decision 0061, PAM: CyberArk for vault and rotation, isolated and recorded admin sessions kept seven years, and just-in-time access, superseding 0043 (BeyondTrust). Decision 0062: CyberArk also holds app and pipeline secrets, synced into each cloud's store by Secrets Hub, superseding 0045 (HashiCorp Vault). Decision 0063: Cloudflare WAF and DDoS in front of every public app in all three clouds. Decision 0064: Microsoft Purview for data loss prevention. Decision 0065: ServiceNow for ITSM, change, the CMDB and service catalogue, and IRM. Decision 0055 (Prisma Access private access) withdrawn: staff access is out of landing zone scope; it leaves the tooling spec and capabilities. Every PAM reference, the connector and the overview diagram now name CyberArk.
- Decisions 0039 and 0040 now say Wiz owns the cloud asset inventory, and Sentinel handles monitoring and notification of critical findings, break-glass use and log sources that stop arriving.
- GR-06 on AWS: the `lz-rcp-log-protection` RCP on the Security OU stops anyone deleting log files from the Control Tower log buckets; Control Tower's mandatory controls already protect the buckets. Security Lake now keeps one year, as the searchable copy (decision 0066), and is the one normalised OCSF feed for AWS tools (decision aws/0024).
- Retirement after the hold (#209): the daily `retire` workflow (off) runs the closing apply once `closeAfter` passes, calls the CMDB with `scripts/pipeline/cmdb.py`, then opens a pull request from `scripts/retire.py` that removes the closed tenant folders and trims the request, or moves a retired app's request to `requests/archive/`.
- `data-platform` and `web-app` blueprints for AWS, Azure and GCP (#215), on a shared `blueprints/base` that now holds the account-level parts and the common workload pieces. The ai-agent workload parts call the base, with `moved` blocks so re-pinned tenants keep their state. Both types are pinned to the #259 merge, with sample requests `rska` (data-platform, GCP) and `brpt` (web-app, AWS) and their tenants.
- Social preview (`docs/images/social.png`) drawn by `scripts/diagrams/social.py`, from one template shared with aml-agents.
- Clean recovery environments (#233): `sec-recovery` in AWS (Melbourne vault fed only by the central vault, isolation SCP), Azure (Australia Southeast resource group, isolation policy, PIM-only restore roles) and Google Cloud (network org policies on the project, PAM entitlement), with tests. The clean recovery runbook lists them.
- AWS network hub shares `bedrock-agentcore-control` and `execute-api` interface endpoints with their private hosted zones (#242), so app pipelines manage AgentCore and reach private API Gateway APIs from inside the VPC.
- Backup vaults a single admin can't weaken (#232): an AWS logically air-gapped vault in Melbourne for tier-critical copies with a multi-party approval team, an Azure Resource Guard in the security subscription over both central vaults, and a Google Cloud IAM deny policy so only backup admins restore from or change the central vault.
- Decommission end to end (#209): a Decommission request now reaches all three clouds (start date = `closeAfter` less the 30-day hold) and asks for a reason and a final backup record; vending refuses it while another request lists the app in `dependsOn`. AWS matches Azure and GCP: Suspended OU, team access and pipeline role policies removed, VPC detached from Cloud WAN, then the VPC deleted and the account closed after the hold. Every cloud returns the network block at close.
- Resilience Hub readiness for AWS critical and important workloads (#234, part): the ai-agent blueprint registers a service with the tier's RTO, RPO and backup interval, finding resources by their `app-code` tag. Tenants pick it up when re-pinned.
- Post-deploy verify (#211): `apply-root.yml` (off) checks each tenant after apply with a refresh-only plan and `scripts/pipeline/verify-tenant.py` (OU or folder, GR-08, deploy trust, budget, tags), and the ServiceNow callback closes the ticket only when every folder verifies.
- Yearly owner attestation (#214): [attestation standard](docs/standards/attestation.md), `metadata.attestedOn` on requests, and `scripts/check-attestation.py` with a monthly `attestation` workflow (off) listing apps due, overdue, escalated or orphaned.
- Sandbox expiry (#212): `spec.sandboxExpires` is required with `sbx`, vending refuses a past date or one more than 90 days out, and `scripts/check-sandboxes.py` with a daily `sandbox-expiry` workflow (off) warns 14 days ahead and raises the Decommission.
- Provider contacts on every vended home (#213): AWS security, billing and operations alternate contacts, a Defender for Cloud security contact on each Azure subscription (the SOC stays on it), and GCP Essential Contacts by category. Blueprints take a `contacts` input; tenants pick it up when they are re-pinned.
- Identity and access diagram (`docs/images/identity.svg`), drawn by `scripts/diagrams/identity.py`: people, pipelines and break-glass across AWS, Azure and Google Cloud side by side. It replaces the three per-cloud identity diagrams.
- Logging and detection diagram (`docs/images/logging.svg`, drawn by `scripts/diagrams/logging.py`): AWS, Azure and Google Cloud side by side, from collection and locked retention through native detection to Sentinel and the SOC.
- Architecture overview redrawn (`docs/images/overview.svg`, drawn by `scripts/diagrams/overview.py`) in the vending diagram's style: one way in, three cloud-native landing zones, one intent across every cloud, and bank shared services. It fixes Google Cloud identity (Entra sign-in, not Cloud Identity) and no longer lists Entra as a bank service.
- Network diagram (`docs/images/network.svg`, drawn by `scripts/diagrams/network.py`): AWS, Azure and Google Cloud side by side, with ingress and egress through each cloud's own edge, inspection in every cloud, hubs in Sydney and Melbourne with failover, prod and nonprod networks, hybrid links from the bank, links between clouds, the address plan, trust zones, DNS and private endpoints. It replaces the three per-cloud network images.
- Every image now lives in `docs/images/` with short names (`overview.svg`, `vending.svg`, `map.svg`, `social.png`), and what draws them is in `scripts/diagrams/`. The draw.io sources and the three per-cloud layer images are removed (the repository map covers layers 00 to 60).
- Multi-cloud account vending diagram (`docs/images/vending.svg`), drawn by `scripts/diagrams/vending.py`: ServiceNow, GitHub and cloud lanes, the three approval gates, the change record before prod apply, and failure paths. It replaces the draw.io vending diagram.
- `docs/guides/walkthrough.md`: the repo end to end through one request, with a folder map.
- AWS ai-agent blueprint: a Cedar policy engine on each tools gateway (enforcing in prod, `LOG_ONLY` elsewhere until a tenant enforces it) and CloudWatch Transaction Search in every region; `lz-scp-ai` lets `*-evaluations` roles reach approved models without a VPC endpoint, for AgentCore Evaluations judges (decision aws/0023).
- `lz-scp-pipeline-only` also holds team roles to their deploy role's `lz-role-prefix` tag and refuses admin managed policies outside the identity admins (decision aws/0022).
- `modules/aws/app-role` and a vended permissions boundary per AWS account (`PERMISSIONS_BOUNDARY_ARN`): team repos make their own roles, named `<app>-<env>-*` and always inside the boundary. The deploy role, `lz-scp-pipeline-only` (GR-05) and Checkov `CKV_LZ_5` enforce it (decision aws/0021).
- GR-07 app-code check: the `app-code` tag must be four lowercase letters. On every plan through the tags module and OPA; in AWS, Azure and GCP built but off behind `enforce_app_code_tag`.
- Private VPCs from the request form: vending builds one from IPAM and attaches it to Cloud WAN (decision aws/0020).
- Shared endpoints for Step Functions, EventBridge, AppConfig, Bedrock Agents and AgentCore Gateway.
- `check.sh --changed` also checks callers and anything that reads a changed policy, template or mock.
- Draw.io architecture and vending diagrams with official cloud icons.
- Renovate config, staged off as an alternative to Dependabot.
- Per-cloud platform READMEs with layer, network and identity diagrams, and a guide for connecting ServiceNow.

### Changed
- The README reads top down, with the detail in folds, and its sample request and Terraform match the repo again.
- Clean recovery environments ready to restore into (#233, decision 0078): no internet path in any cloud, no break-glass exemption from the AWS isolation SCP, an AWS Backup restore role in `sec-recovery`, Azure private subnets and no public IPs, NAT or private endpoints, and Google Cloud restores run by backup admins through PAM with the vault agent allowed in `sec-recovery`.
- The README, walkthrough, roadmap and delivery spec say which checks are on and which workflows wait for cloud accounts.
- Guardrails map to ASD Essentials for enterprise IT in place of the Essential Eight, with no maturity target (decision 0072).
- An important prod workload gets a Melbourne folder when its request names a recovery region. amla and tcla run in Sydney only, an accepted risk (decision 0071).
- `confidential` data is Sydney and Melbourne only, as the placement policy already had it. The production guide, roadmap and AI wording now match the code.
- Tenants amla and tcla move to the current blueprint: the `company` tag, the shared base, no vended model profile (each app makes its own), private API and Cognito access, and AI calls that stop at the account's budget. The plan check and every cloud's required-tag policy now refuse a resource with no `company`.
- One exchange rate: AWS budgets convert at A$1.55 to the US dollar, the rate aml-agents costs with.
- Only real tenants stay under `tenants/`: `amla` and `tcla`. The sample teams `frda` and `doca` are now test requests for Azure and Google Cloud under `tests/requests/`, and `rska` and `brpt` are gone.
- Names that started with `bank` now start with `reef`, for the fictional Reef Financial Group: accounts, projects, management groups, state buckets, domains and addresses. `bank` is left only as the code for Reef Bank, one of the three companies.
- GR-13 on AWS approves models by exact version (#282): Claude Haiku, Sonnet and Opus 5.5 through the `au.` profiles, and Titan Text Embeddings V2. Wildcards are refused (decision aws/0025).
- The AWS ai-agent blueprint no longer vends an inference profile (#283). Team repos make their own, one per model, and the deploy role refuses one without the account's cost tags (decision aws/0026). Tenants get this once they're re-pinned.
- README assurance language tightened: a new opening with an offline-assurance statement, pinning described by mechanism (no committed provider lock files), guardrails described as a deployment sequence, content filtering described as configured rather than verified at runtime, a status column on the architecture principles, GR-13 in its own AI governance row, one ServiceNow status note in Workload vending, and Companion resources linking aml-agents and the AI Security Handbook.
- README wording for an enterprise platform repository: the overview image leads, keyless claims are scoped to cloud sign-in, vending steps say what's built, switched off or only designed, and the deployment limits sit in one section. The About text and social preview match.
- AWS tenants re-pinned to `aa1a124`: Resilience Hub readiness, the Claude 5.5 model IDs and the new decommission steps reach `amla`.
- Control matrix checked against the December 2026 ISM (#227): every mapped ID is still current, and GR-05 adds the CI/CD identity controls ISM-2212, 2225 and 2227, GR-09 adds ISM-2228 and GR-13 adds ISM-2169 (AWS AI opt-out policy).
- GR-10 to GR-14 are in place from day one (#226): Azure assigns GR-10, GR-11 and GR-14 to the bank in DoNotEnforce (new `live-audit` stage) and enforced on the canary, Google Cloud runs GR-10 and GR-11 as a dry run at the organisation and enforced on Policy Staging, and GR-13 is marked day one. Promotion to deny is a stage change with the guardrail owner's approval.
- Azure tenants re-pinned to `b89adb2`, so each vended subscription gets Defender CSPM in code (#240).
- Azure `id-lz-deploy` no longer holds Owner (#220): Contributor, Resource Policy Contributor, a role-definition writer and a conditioned RBAC Administrator that can grant only allow-listed roles to service principals and groups. Defender CSPM moves from the ALZ policy (which needs Owner) to code on every platform and vended subscription, and the platform admin Owner grant moves to 00-bootstrap (decision azure/0020).
- Production applies wait for an authorised ServiceNow standard change (#210): `apply-root.yml` (off) raises it from the plan with the PR and requested item, waits for Scheduled before the prod approval, and closes it with the result (`scripts/pipeline/change.py`).
- Tenants pin the ai-agent blueprint at db1778b (#213) in all three clouds and pass `contacts` from the request, so every vended home gets its provider security, billing and operations contacts. `spec.contacts` takes optional `security`, `operations`, `billing` and `phone`.
- Diagram style spec deduped into one set of rules in `scripts/diagrams/README.md`, and AGENTS.md rule 27 makes every diagram change follow it (#230). Resilience standard and image now agree with the backup standard, and a clean recovery runbook is added.
- AWS tenants pin the ai-agent blueprint at bde4634 (#204): their gateways get a policy engine, enforcing in prod and logging only in dev and test, and Transaction Search is on. Their deploy roles carry `lz-role-prefix` and they no longer pass an agents list.
- The AWS ai-agent blueprint no longer creates agent roles or AgentCore workload identities; team repos create them inside the boundary (decision aws/0021).
- AGENTS.md is now the SRE team's operating manual: change classes, SDLC gates, commands and a review checklist.
- README restructured as a reference architecture.
- The guardrail catalogue states each control's domain and phase, and exactly where GR-02, 05, 06, 13 and 14 stop.
- aml-agents moves to the important tier with a test account, six agents and a private VPC per account.
- Request budgets are in AUD (`budgetMonthlyAud`). Azure and GCP budgets use them as is; AWS budgets convert to USD at `AUD_TO_USD` in `scripts/vend.py`.
- App codes are exactly four lowercase letters from the CMDB (decision 0060). The example teams are now `amla`, `doca` and `frda`, and the platform's code is `plat`. Requests carry a readable `appName`.
- Tenants pin blueprints at 5d4d905 and carry the six tags and their owner group.
- Six mandatory tags instead of eight: `app-code`, `environment`, `owner` (a team group ID), `cost-centre`, `data-classification` and `criticality`. `repo` and `commit` are still stamped by the pipeline but no longer mandatory (decision 0060).
- The ServiceNow form is short: app code, workload type, environments and budgets, with the rest read from the CMDB record. `x-source` in the request schema says who fills each field.

### Fixed
- amla's request: dev and test budgets that were agreed in US dollars are now in Australian dollars, prod's is confirmed at A$10,000, all five systems it depends on are listed, and the exit plan path is right.
- The OPA tag helper reads `default_tags` when a plan has `tags` as null, so GR-07 no longer skips those resources.
- Policy tests: the sandbox network fixture carries `sandboxExpires` and is checked on a fixed date, so it passes the schema again after #212.
- CPS 230 paragraph numbers in the control matrix now match the July 2026 standard (#231): offshoring notice 60(b), change management risk 23 and 25, service providers 47 and 52, tolerance levels 37, testing 42 and 43.
- Claude 5.5 Bedrock IDs match AWS's model cards (#246): `au.anthropic.claude-sonnet-5-5` and `anthropic.claude-opus-5-5`, with no `-v1:0` suffix, in the ai-agent blueprint default and the 40-security tests.
- `docs/spec/delivery.md`: six required tags, not eight, and the app owner approves requests, matching the tagging standard and the ServiceNow guide.
- Vending escapes request values in generated Terraform and rejects malformed request files.
- The AWS region guardrail allows the global RAM calls the Cloud WAN share needs.
- AppConfig is an approved AWS service, matching its endpoint.
- Team VPC sizes are validated (/18 to /26).
- Prod environments here, and every environment in a vended team repo, allow deploys from `main` by name, so the limit works with a ruleset.

## 1.3.0, 19 December 2026

### Changed
- Guardrails classified per cloud, with residual risk kept apart from accepted risk and a rollback for audit to deny.
- Framework mapping checked against the ISM catalogue, CPS 230 and CPS 234, with CPG 235 added.

### Added
- Resiliency in Azure is an approved service: the intent names each cloud's readiness view (decision 0079).
- The forensics group is `cld-security` in every cloud: Azure and Google Cloud evidence and signing rights moved from placeholder SOC and SecOps groups to it, matching AWS and the Sentinel alert (decision 0076).
- Exceptions must be scoped, time-bound, traceable and revocable.
- Runbooks for log delivery health and tool offboarding; resilience targets kept apart from demonstrated results.
- Vending refuses unsafe placements, missing recovery for critical apps, duplicate apps and orphaned tenants.
- Brownfield promotion blocks on public exposure, overlapping ranges and unapproved regions.

### Fixed
- AWS deploy roles can't change their own trust. GCP blocks external IPv6. Team workflows no longer pass expressions into scripts.

## 1.2.0, 19 December 2026

### Added
- Resiliency in Azure is an approved service: the intent names each cloud's readiness view (decision 0079).
- The forensics group is `cld-security` in every cloud: Azure and Google Cloud evidence and signing rights moved from placeholder SOC and SecOps groups to it, matching AWS and the Sentinel alert (decision 0076).
- OPA and Checkov on every real plan, and apply uses the plan the reviewer approved.
- Control matrix, AI agent standard with a kill switch and eval gate, trust-boundary checks, five architecture diagrams and a compatibility matrix.

### Changed
- Guardrails say what they actually enforce in each cloud. Portability is app portability. CPS 230 materiality is the bank's own call.
- Repo security settings and the main ruleset are on.

## 1.1.0, 19 December 2026

### Changed
- The bank is unnamed, and names are `app-env` with an optional business unit prefix.

## 1.0.0, 19 December 2026

### Added
- Resiliency in Azure is an approved service: the intent names each cloud's readiness view (decision 0079).
- The forensics group is `cld-security` in every cloud: Azure and Google Cloud evidence and signing rights moved from placeholder SOC and SecOps groups to it, matching AWS and the Sentinel alert (decision 0076).
- AWS, Azure and GCP landing zones, vending, brownfield intake, AI agent blueprints, a cross-cloud pipeline built and switched off, and tooling hooks.
