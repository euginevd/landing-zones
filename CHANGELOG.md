# Changelog

Versions follow semantic versioning for the repo as a whole. Tenants pin blueprints by commit SHA in `scripts/vend.py`. See [docs/compatibility.md](docs/compatibility.md) for what each release was tested with.

## Unreleased

- Teams can ask for a private network on the request form. On AWS, vending builds a VPC from the IP plan, attaches it to Cloud WAN and gives the team repo its IDs (#105, decision aws/0020).
- Team accounts can now attach to the core network, and draw ranges from the right IPAM pool in dev and test (#105).
- The shared ECR endpoints resolve under the names AWS clients use, and the hub shares endpoints for Step Functions, EventBridge, AppConfig, Bedrock Agents and AgentCore Gateway (#105).
- aml-agents moves to the important tier, gains a test account, six agents and a private VPC in each account, and drops its Melbourne folder, which only critical apps get (#105).

## 1.3.0, 19 December 2026

A refinement pass that fixed only genuine gaps.

- Guardrails classified per cloud for all 14 controls, including procedural layers and the principals each native control exempts. Residual risks are kept apart from accepted risks, and audit-to-deny has a rollback (#98).
- Exceptions must be scoped, time-bound (12 months), traceable and revocable, checked with bad samples (#98).
- Framework mapping corrected against ASD's ISM catalogue and the current CPS 230 and CPS 234. CPG 235 added. Platform, workload and organisation responsibilities split (#98).
- Log delivery health runbook, tool offboarding, resilience targets versus demonstrated results, platform failure scenarios, and traffic that bypasses central inspection (#98).
- AWS deploy roles can't change their own trust or other pipeline roles. GCP blocks external IPv6. Team deploy workflows pass values through env, closing an injection path and fixing a broken tags value. The trust-boundary check refuses `${{ }}` in scripts and deploys without concurrency (#100).
- Vending refuses offshore recovery of confidential data, a recovery region equal to the primary, critical workloads without recovery, blocked or unexplained placements, duplicate apps and orphaned tenant folders (#100).
- Brownfield promotion also blocks on public exposure, overlapping ranges and resources outside approved regions, with entry, quarantine, rollback and exit documented. Tenants re-pinned (this release).

## 1.2.0, 19 December 2026

From two reviews of the repo, taken where they held up against the code.

- OPA guardrails and Checkov run on every real plan, and merges apply the same plan the reviewer approved (#76).
- Azure platform stores get private endpoints and a runner subnet; break-glass alarms reach security from every region; Pub/Sub keys fixed; retired models replaced (#76, #78, #80).
- Repo security settings and the main ruleset are on for this repo (#80).
- README reframed around how the landing zones would be built going into 2027 (#86).
- Guardrails say what they actually enforce: native prevention, pipeline prevention or detection in each cloud, with residual gaps for GR-05 to GR-12 (#82).
- Portability narrowed to app portability; infrastructure is rebuilt by vending and managed services are migrated (#82).
- CPS 230 materiality is the bank's own assessment (#82).
- Control matrix with framework mapping, implementation, enforcement, tests, limits and owner, checked by the policy tests (#84).
- AI agent standard splitting platform and app-owner responsibilities; a tested kill switch in each cloud; an eval gate before team deploys (#88).
- Trust-boundary checks for OIDC subjects, plan identities, untrusted triggers, action pinning and the attested saved-plan apply (#90).
- Five architecture diagrams (#92).
- Compatibility matrix, this changelog and a low-cost path for practitioners; tenants re-pinned (this release).

## 1.1.0, 19 December 2026

- The bank is unnamed: bank.example.com, the `bank` prefix and "a fictional Australian bank" (#70, #71).
- Names are app-env, with an optional business unit prefix; tenants live in `tenants/<app>/<cloud>/<env>/<region>` (#73, #74).

## 1.0.0, 19 December 2026

- AWS, Azure and GCP landing zones, 13 build steps each, vending, brownfield intake and AI agent blueprints (#44 to #65).
- Cross-cloud pipeline, built and switched off (#66); tooling hooks (#67); README and production guide (#68).
