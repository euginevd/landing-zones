# Checkov custom checks

Custom checks for landing-zone guardrails, run with the built-in Checkov checks. [`checkov-plan.yaml`](../checkov-plan.yaml) is what the pipeline runs on real plans, with a reason for every check it skips.

```sh
checkov -d <folder> --external-checks-dir policies/checkov
```

| Check | Guardrail |
| --- | --- |
| CKV_LZ_1 | GR-01 allowed regions (Azure, GCP; AWS regions come from the provider) |
| CKV_LZ_3 | GR-03 no public storage |
| CKV_LZ_7 | GR-07 required tags |
| CKV_LZ_9 | GR-09 no long-lived keys |

`tests/policies/insecure/terraform` must fail these; `tests/policies/secure/terraform` must pass.
