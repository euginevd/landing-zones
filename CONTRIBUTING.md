# Contributing

The rules for people and AI coding agents are the same, and they're in [AGENTS.md](AGENTS.md). This is the short version.

1. Every change starts from an issue, except a typo. Use the issue templates, and say which change class it is (AGENTS.md section 2).
2. Branch from `main`, keep the branch short-lived, and keep the change to one slice: one module, layer or tenant.
3. Run the checks for what you changed:
   ```sh
   scripts/check.sh --changed   # fmt, validate and test the folders you touched and their callers
   scripts/policy-test.sh       # OPA, Checkov, schemas, vending and control mapping
   ```
   Docs-only changes need no Terraform runs.
4. Open a pull request that says `Closes #n`, fill in the template, and paste the check output.
5. [CODEOWNERS](.github/CODEOWNERS) decides who reviews. Sensitive changes (identity, network, keys, logging, guardrails, prod tenants, exceptions) need two reviewers, one from security.

## Rules worth knowing

- Never edit `docs/intent.md` without its own issue and the owner's approval.
- Tenant folders are generated from request files. Change the request, not the tenant.
- Pin versions exactly. Tenants pin blueprints by commit SHA in `scripts/vend.py`.
- No secrets, state, `.tfvars`, real IDs or personal data. The repo is public.
- Every resource carries the seven mandatory tags ([tagging.md](docs/standards/tagging.md)).
- A new guardrail gets its ID in [guardrails.md](docs/standards/guardrails.md) before any cloud code.
- Diagrams are drawn by scripts in `scripts/diagrams/` and follow the style spec in its [README](scripts/diagrams/README.md). Change the script, not the SVG.
- User-facing changes get one line in [CHANGELOG.md](CHANGELOG.md).
