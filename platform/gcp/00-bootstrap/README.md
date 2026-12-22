# GCP 00-bootstrap

Terraform state and the pipeline's service accounts, following the enterprise foundations blueprint's `0-bootstrap` without its Cloud Build project. Spec: docs/spec/gcp.md section 1.

## What it builds

| Piece | What it does |
| --- | --- |
| Bootstrap folder, `sec-tf-seed` | The seed project, with a deletion lien |
| State bucket | `reef-lz-tfstate-syd`: versioned, uniform access, public access prevention, HSM-protected CMK |
| Workload Identity Federation | A pool that accepts only the group's GitHub owners |
| `sa-lz-plan` | Read-only at the organisation, trusted for pull requests and the `gcp-plan` environment |
| `sa-lz-deploy` | Builds folders, projects, policy, logging and networks, trusted only for the `gcp-prod` environment |

No service account keys exist. The pipeline impersonates the service accounts through `google-github-actions/auth`.

## State and regions

One state. It starts local and moves into the bucket it creates. `backend.hcl` (not committed) holds `bucket = "reef-lz-tfstate-syd"` and `prefix = "platform/gcp/00-bootstrap"`.

## By hand

Run once by an organisation administrator, then only through the pipeline:

```bash
terraform init -backend=false && terraform apply
terraform init -backend-config=backend.hcl -migrate-state
```

## Done when

`terraform init` works against remote state, and the pipeline impersonates both service accounts with no key. Tested by `tests/bootstrap.tftest.hcl`.
