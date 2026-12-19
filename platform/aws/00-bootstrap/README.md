# AWS 00-bootstrap

The organisation, the Control Tower landing zone, Terraform state and the pipeline's roles. Spec: docs/spec/aws.md section 1.

## What it builds

| Piece | What it does |
| --- | --- |
| AWS Organizations | All features, every policy type, trusted access for the services the landing zone uses |
| Shared accounts | `sec-log-archive`, `sec-security-tooling`, and the backup accounts `sec-backup-vault` and `sec-backup-admin` |
| Control Tower 4.0 | Governs Sydney, Melbourne and Singapore, with CloudTrail, Config and AWS Backup on and logs kept seven years |
| State bucket | S3 native locking, KMS, versioning |
| Pipeline roles | `lz-plan` (read-only) and `lz-deploy`, trusted through GitHub OIDC from this repo only |

## State and regions

One state, in the management account. It starts local and moves into the bucket it creates.

## By hand

Run once with an admin credential, then never again outside the pipeline:

```sh
terraform init -backend=false
terraform apply
terraform init -backend-config=backend.hcl -migrate-state
```

## Done when

`terraform init` works against remote state, and the pipeline can assume both roles. Tested by `tests/bootstrap.tftest.hcl`.
