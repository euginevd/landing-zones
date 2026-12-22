# Prompt: review a pull request

Review this pull request against AGENTS.md and docs/standards/. Check, in order:

1. Does it trace to an issue, and does it do what the issue's "done when" says?
2. Do new resources carry the seven mandatory tags and follow the naming standard?
3. Could it weaken a guardrail (GR-01 to GR-14), widen access, or add a long-lived credential?
4. Are providers and modules pinned, and do the tests prove the behaviour rather than just the syntax?
5. Is anything hand-edited that should be generated (tenants)?

Report findings by severity, with file and line. Don't approve; a person decides.
