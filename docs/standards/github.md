---
type: standard
owner: Cloud Platform
status: current
last-reviewed: 2026-12-19
next-review: 2027-12-19
policy: Information Security Policy v3.2
phase: day one
---

# GitHub standard

## This repo

- `main` protected by a ruleset: pull request required, one approval from someone other than the author, CODEOWNERS review, squash merge only, no force push, no deletion, required status checks once workflows are on. The ruleset is code in `platform/shared/github/` and `scripts/github/ruleset-main.json`.
- Secret scanning with push protection, Dependabot alerts and security updates, private vulnerability reporting, code scanning through GitHub Advanced Security.
- Actions: default token read-only, actions pinned to a full commit SHA, only allow-listed actions, OIDC for every cloud sign-in.
- Environments `dev` and `prod`; `prod` needs a required reviewer.
- Labels: `cloud: aws|azure|gcp|cross-cloud`, `type: build|change|bug|exception`, `step: 01` to `step: 15`.
- Wiki and Projects off.

## Who can do what

| Who | Repo access |
| --- | --- |
| Platform engineers | Write through pull requests, approve platform/ and modules/ |
| SREs and CloudOps | Write through pull requests, approve runbooks and ops changes |
| Security engineering | Read, and required approver on policies/ and guardrails |
| SecOps | Read |
| Auditors and risk | Read |
| Product teams | Read; they work in their own vended repos |
| AI agents | Open pull requests on branches, never merge, never edit intent.md without the owner's approval |

Repo description, topics and settings are applied by the scripts in `scripts/github/`.

## Team repos

Created at vending from `templates/team-repo/`, named after the app, with the team's group given write access and the same ruleset, security settings and Actions defaults.

## Agent identities

Each coding agent runs under its own GitHub identity (a GitHub App or machine user), separate from the engineer who started it. Agents open pull requests and never merge. Commits carry no AI attribution trailers; the agent identity on the pull request is the record.

## Enforcement

- `scripts/github/apply-ruleset.sh`, `apply-security-settings.sh` and `apply-environments.sh` apply the settings as code.
- `scripts/check-trust-boundaries.py` checks the workflows.

## Exceptions

Exceptions go in the [exceptions register](../../policies/exceptions/README.md): one control, one scope, an owner, platform and security approval, and an expiry within 12 months.
