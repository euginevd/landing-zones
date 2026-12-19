# Azure 00-bootstrap

Run once by hand from a Global Administrator's workstation, then never again outside the pipeline. Follows the ALZ accelerator's bootstrap, run in this repo's own pipeline (docs/spec/azure.md section 1).

Creates, in infra-management:

- Terraform state: storage account `banklztfstatesyd` with versioning, 90-day soft delete, an HSM-backed customer-managed key, Entra-only access and a delete lock. The azurerm backend locks state with blob leases.
- `id-lz-plan`: Reader on the tenant root group, trusted for pull requests and the `azure-plan` environment.
- `id-lz-deploy`: Owner on the tenant root group, trusted only for the `azure-prod` environment.

Both are user-assigned managed identities with federated credentials for GitHub OIDC. There are no client secrets.

```bash
# First run, local state. setup_ips lets this workstation in until the private endpoints exist (docs/guides/production.md section 3).
terraform init -backend=false && terraform apply -var 'setup_ips=["203.0.113.50"]'
terraform init -backend-config=backend.hcl -migrate-state   # then move state in
```

`backend.hcl` (not committed) holds the values from the `state_backend` output plus `key = "platform/azure/00-bootstrap.tfstate"`.
