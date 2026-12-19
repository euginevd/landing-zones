# Tagging as code

The rule in docs/standards/tagging.md, enforced in four places:

- `modules/shared/tags`: builds and validates the eight tags.
- `policies/opa/guardrails/guardrails.rego` (GR-07): every plan.
- `policies/guardrails/aws/tag-policy.json.tftpl`: the AWS tag policy.
- `policies/guardrails/azure/` and GCP label checks, added with each cloud.
