# Skill: add a guardrail

1. Give it the next free ID in docs/standards/guardrails.md, with type, phase and its build in each cloud.
2. Map it in `policies/controls/` to APRA, the Essential Eight, CIS and the ISM.
3. Write the cloud code in `policies/guardrails/<cloud>/`, with the ID in its name or metadata.
4. Add an insecure sample in `tests/policies/insecure/` that the guardrail must block or flag, and a test.
5. Ship it in audit or dry-run mode first (Policy Staging, the canary hierarchy, or dry-run org policy), then switch to deny in a later pull request.
