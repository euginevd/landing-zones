# Checkov custom checks

Custom checks for landing-zone guardrails, run with the built-in Checkov checks. [`checkov-plan.yaml`](../checkov-plan.yaml) is what the pipeline runs on real plans, with a reason for every check it skips.

```sh
checkov -d <folder> --external-checks-dir policies/checkov
```

| Check | Guardrail |
| --- | --- |
| CKV_LZ_1 | GR-01 allowed regions (Azure, GCP; AWS regions come from the provider) |
| CKV_LZ_3 | GR-03 no public storage |
| CKV_LZ_5 | GR-05 team roles only through [`modules/aws/app-role`](../../modules/aws/app-role/), inside the vended boundary (team repos' own Terraform) |
| CKV_LZ_6 | GR-05 no AdministratorAccess, PowerUserAccess, IAMFullAccess or job-function policies on a role (with the built-in CKV_AWS_62 for `*` on `*` inline) |
| CKV_LZ_7 | GR-07 required tags |
| CKV_LZ_9 | GR-09 no long-lived keys |

`tests/policies/insecure/terraform` must fail these; `tests/policies/secure/terraform` must pass.
