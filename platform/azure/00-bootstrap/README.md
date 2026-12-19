# Azure 00-bootstrap

Terraform state and the pipeline's identities, following the ALZ accelerator's bootstrap. Spec: docs/spec/azure.md section 1.

## What it builds

All in infra-management:

| Piece | What it does |
| --- | --- |
| State storage | `banklztfstatesyd`: versioning, 90-day soft delete, an HSM-backed customer-managed key, Entra-only access and a delete lock. The azurerm backend locks state with blob leases |
| `id-lz-plan` | Reader on the tenant root group, trusted for pull requests and the `azure-plan` environment |
| `id-lz-deploy` | Owner on the tenant root group, trusted only for the `azure-prod` environment |

Both identities are user-assigned managed identities with federated credentials for GitHub OIDC. There are no client secrets.

## State and regions

One state, in Australia East. It starts local and moves into the storage account it creates. `backend.hcl` (not committed) holds the `state_backend` output plus `key = "platform/azure/00-bootstrap.tfstate"`.

## By hand

Run once from a Global Administrator's workstation, then never again outside the pipeline. `setup_ips` lets the workstation in until the private endpoints exist (docs/guides/production.md section 3).

```bash
terraform init -backend=false && terraform apply -var 'setup_ips=["203.0.113.50"]'
terraform init -backend-config=backend.hcl -migrate-state
```

## Done when

`terraform init` works against remote state, and the pipeline signs in as both identities with no stored secret. Tested by `tests/bootstrap.tftest.hcl`.
