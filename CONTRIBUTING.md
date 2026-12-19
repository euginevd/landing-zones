# Contributing

Every change starts from an issue, except small fixes such as a typo. See [docs/intent.md](docs/intent.md) section 1.11.

1. Pick or raise an issue. Build steps, changes, bugs and exceptions each have a template.
2. Branch from `main`, keep the branch short-lived, and keep the change to one slice of the repo where you can.
3. Run the checks before you push:
   ```sh
   scripts/check.sh <folder>   # fmt, validate, test
   scripts/policy-test.sh      # OPA and Checkov
   ```
4. Open a pull request that says `Closes #n` for each issue it finishes, and fill in the template.
5. CODEOWNERS decides who reviews. Security engineering approves anything under `policies/`.

## Rules worth knowing

- Never edit `docs/intent.md` without an issue and the owner's approval.
- Tenant folders are generated from request files. Change the request, not the tenant.
- Pin provider versions exactly. Tenants pin blueprint versions by tag.
- No secrets, state, `.tfvars` or real account IDs in the repo.
- Every resource carries the eight required tags (docs/standards/tagging.md).
- A new guardrail gets its ID in docs/standards/guardrails.md before any cloud code.

AI coding agents follow [AGENTS.md](AGENTS.md).
