# AWS 00-bootstrap

Run once by hand from the management account, with local state, then migrate the state into the bucket it creates.

Creates:

- AWS Organizations with all features, every policy type, and trusted access for the services the landing zone uses.
- The Control Tower shared accounts (`sec-log-archive`, `sec-security-tooling`) and the backup accounts (`sec-backup-vault`, `sec-backup-admin`).
- The Control Tower landing zone 4.0, governing Sydney, Melbourne and Singapore, with CloudTrail, Config and the AWS Backup integration on and logs kept seven years.
- The state bucket (S3 native locking, KMS, versioning).
- `lz-plan` (read-only) and `lz-deploy` roles, trusted through GitHub OIDC from this repo only.

```sh
terraform init -backend=false
terraform apply                       # by hand, with an admin credential, once
terraform init -backend-config=backend.hcl -migrate-state
```

Done when: terraform init works against remote state, and the pipeline can assume both roles. Proven by `tests/bootstrap.tftest.hcl`.
