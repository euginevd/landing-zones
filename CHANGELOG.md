# Changelog

Versions follow semantic versioning for the repo as a whole. Git tags can't be pushed from the build environment, so each release names the commit it was cut from; tenants pin blueprints by commit SHA in `scripts/vend.py`. See [docs/compatibility.md](docs/compatibility.md) for what each release was tested with.

## 1.2.0, 19 December 2026

From two reviews of the repo, taken where they held up against the code.

- OPA guardrails and Checkov run on every real plan, and merges apply the same plan the reviewer approved (#76).
- Azure platform stores get private endpoints and a runner subnet; break-glass alarms reach security from every region; Pub/Sub keys fixed; retired models replaced (#76, #78, #80).
- Repo security settings and the main ruleset are on for this repo (#80). The workflows are still switched off.
- README reframed around how the landing zones would be built going into 2027 (#86).
- Guardrails say what they actually enforce: native prevention, pipeline prevention or detection in each cloud, with residual gaps for GR-05 to GR-12 (#82).
- Portability narrowed to app portability; infrastructure is rebuilt by vending and managed services are migrated (#82).
- CPS 230 materiality is the bank's own assessment (#82).
- Control matrix with framework mapping, implementation, enforcement, tests, limits and owner, checked by the policy tests (#84).
- AI agent standard splitting platform and app-owner responsibilities; a tested kill switch in each cloud; an eval gate before team deploys (#88).
- Trust-boundary checks for OIDC subjects, plan identities, untrusted triggers, action pinning and the attested saved-plan apply (#90).
- Five architecture diagrams (#92).
- Compatibility matrix, this changelog and a low-cost path for practitioners; tenants re-pinned (this release).

Not taken: switching on the workflows (waiting on the owner), deploying to real clouds (code only), and committing lock files (can't be verified against the registry from the build environment).

## 1.1.0, 19 December 2026

- The bank is unnamed: bank.example.com, the `bank` prefix and "a fictional Australian bank" (#70, #71).
- Names are app-env, with an optional business unit prefix; tenants live in `tenants/<app>/<cloud>/<env>/<region>` (#73, #74).

## 1.0.0, 19 December 2026

- AWS, Azure and GCP landing zones, 13 build steps each, vending, brownfield intake and AI agent blueprints (#44 to #65).
- Cross-cloud pipeline, built and switched off (#66); tooling hooks (#67); README and production guide (#68).
