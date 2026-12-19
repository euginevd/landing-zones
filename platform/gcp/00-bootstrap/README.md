# GCP 00-bootstrap

Run once by hand by an organisation administrator, then only through the pipeline (docs/spec/gcp.md section 1). Follows the enterprise foundations blueprint's `0-bootstrap`, without its Cloud Build project.

Creates the Bootstrap folder and the `sec-tf-seed` project with a deletion lien, then:

- Terraform state in `arcv-lz-tfstate-syd`: versioned, uniform access, public access prevention, HSM-protected CMK.
- A Workload Identity Federation pool that accepts only the bank's GitHub owners.
- `sa-lz-plan`: read-only at the organisation, trusted for pull requests and the `gcp-plan` environment.
- `sa-lz-deploy`: builds folders, projects, policy, logging and networks, trusted only for the `gcp-prod` environment.

No service account keys exist; the pipeline impersonates the service accounts through `google-github-actions/auth`.

```bash
terraform init -backend=false && terraform apply           # first run, local state
terraform init -backend-config=backend.hcl -migrate-state   # then move state in
```

`backend.hcl` (not committed) holds `bucket = "arcv-lz-tfstate-syd"` and `prefix = "platform/gcp/00-bootstrap"`.
