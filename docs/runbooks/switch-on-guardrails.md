# Switch on the guardrails

Everything below is built but switched off, so the first build isn't slowed down (docs/intent.md 1.8 and 4.2). Switch each piece on only when the owner says so, one at a time, each under its own issue, and fix what it finds before the next.

| Order | Guardrail | How to switch on |
| --- | --- | --- |
| 1 | Git hooks | `lefthook install` on each engineer's laptop (and in agent sandboxes) |
| 2 | Agent hooks | Merge the `hooks` block from `.claude/settings.hooks.disabled.json` into `.claude/settings.json` |
| 3 | Repo security settings | Run `scripts/github/apply-security-settings.sh` (secret scanning, push protection, Dependabot alerts, private vulnerability reporting, read-only Actions token) |
| 4 | Workflows | Rename `.github/workflows/*.yml.disabled` to `.yml`, one workflow per pull request |
| 5 | Dependabot | Rename `.github/dependabot.yml.disabled` to `dependabot.yml` |
| 6 | Ruleset on main | Run `scripts/github/apply-ruleset.sh`, then add each workflow's job as a required check |
| 7 | Environments | Run `scripts/github/apply-environments.sh` (`prod` with a required reviewer) |

From step 6 on, a person approves every merge.

Pipeline done when: a deliberately insecure change gets blocked on its pull request. `tests/policies/insecure/` holds the sample change to try.
