---
type: standard
owner: Security engineering
status: current
last-reviewed: 2026-12-19
next-review: 2027-12-19
policy: Information Security Policy v3.2
phase: day one
---

# Trust boundaries

Where one identity, repo or pipeline stage could reach further than it should, and what holds the line. Each row names the control and the test that proves it with mocked providers. Mocked tests prove the configuration says the right thing; they can't prove a cloud honours it, so each boundary is tested again in the sandbox organisation (production guide, staged rollout).

| Boundary | Control | Proved by | Residual risk |
| --- | --- | --- | --- |
| Deploy identities can't widen their own access | AWS: an SCP stops anyone but the platform deploy role, vending and break-glass changing pipeline roles or OIDC providers. Azure and GCP: team deploy identities may grant only approved roles | `platform/aws/40-security/tests` (`deploy_roles_cannot_change_their_own_trust`), subscription and project vending tests | The platform deploy role can change itself; it's the root of trust, so its use is limited to the platform repo's protected environments |
| Workflow inputs can't inject shell | Expressions reach scripts only through `env`, never `${{ }}` inside `run` | `scripts/check-trust-boundaries.py` and its bad samples in `tests/policies/workflows/bad/` | Scripts must still quote the variables they're given |
| Deploys don't race on shared state | Every deploying workflow has a concurrency group; state backends lock (S3 lock file, blob lease, GCS lock) | `scripts/check-trust-boundaries.py` | A run started outside the pipeline (break-glass) waits on the lock, not the group |
| Pull requests can't deploy | Deploy roles and service accounts trust exact subjects only (main branch or a GitHub environment), never `pull_request` or wildcards; validations refuse anything else | `modules/aws/github-oidc-roles/tests`, `modules/gcp/github-wif/tests`, `modules/azure/subscription-vending/tests` | A person with admin on the repo can change environments; the ruleset and CODEOWNERS limit who that is |
| Untrusted code never gets secrets | No `pull_request_target` or `workflow_run`; checkout without stored credentials; fork pull requests get no OIDC token from GitHub | `scripts/check-trust-boundaries.py` | Third-party actions run with the job's token; all are pinned to a commit SHA and checked by zizmor |
| Plan identities can't change anything | Read-only roles; state readable, only the lock writable | `modules/aws/github-oidc-roles/tests` (`plan_role_writes_only_the_lock`) | Read access to state exposes its contents, including any sensitive outputs |
| What's applied is what was approved | Platform: apply uses the saved plan, its provenance attestation verified, with the lock file it was made from, read-only | `scripts/check-trust-boundaries.py` | A reviewer can approve a plan they didn't read; plans are summarised in the run for review. Team repos plan on the pull request and plan again at deploy from `main`, so what's applied is the merged commit, held for a reviewer in the `prod` environment, not the plan the pull request showed |
| Teams stay in their own lane | Each team's deploy identity writes only its own account, subscription or project, and its own state | Blueprint and tenant tests (`deploy_identity.subjects`, state bucket per team) | Teams can read the outputs of platform layers that vending passes them, nothing more |
| Platform state stays with the platform | Only platform pipelines read platform state; team repos have their own state and never read it | Blueprints read platform state at vending, run by the platform pipeline | Platform state holds IDs and names, not secrets; review any new output before it goes in |
| Runners are isolated | GitHub-hosted runners are ephemeral; Azure's private runners sit in their own runner subnet | Not provable with mocks; checked in the sandbox organisation | Self-hosted runners are only as clean as their image; rebuild them often |
| People can't bypass the pipeline | GR-05 in each cloud | Guardrail tests, control matrix | See guardrails.md section 3 for Azure's inherited and privileged roles |
| AI agents can be stopped | Kill switch per cloud | Gateway and 40-security tests | See ai-agents.md |

## Exceptions

Exceptions go in the [exceptions register](../../policies/exceptions/README.md): one control, one scope, an owner, platform and security approval, and an expiry within 12 months.
