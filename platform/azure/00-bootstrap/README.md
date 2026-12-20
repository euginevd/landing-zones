# Azure 00-bootstrap

Terraform state and the pipeline's identities, following the ALZ accelerator's bootstrap. Spec: docs/spec/azure.md section 1.

## What it builds

All in infra-management:

| Piece | What it does |
| --- | --- |
| State storage | `banklztfstatesyd`: versioning, 90-day soft delete, an HSM-backed customer-managed key, Entra-only access and a delete lock. The azurerm backend locks state with blob leases |
| `id-lz-plan` | Reader on the tenant root group, trusted for pull requests and the `azure-plan` environment |
| `id-lz-deploy` | Contributor, Resource Policy Contributor, `lz-role-definition-writer` and a conditioned Role Based Access Control Administrator on the tenant root group, trusted only for the `azure-prod` environment. The condition lets it grant only the roles in `deploy_grantable_roles`, to service principals and groups, never Owner or User Access Administrator ([decision azure/0020](../../../docs/decisions/azure/0020-deploy-rights.md)) |
| `cld-platform-admin` Owner | Owner on the tenant root group for the PIM-only platform admin group, from `platform_admin_group_object_id`. Here so the pipeline never grants Owner |

Both identities are user-assigned managed identities with federated credentials for GitHub OIDC. There are no client secrets.

## State and regions

One state, in Australia East. It starts local and moves into the storage account it creates. `backend.hcl` (not committed) holds the `state_backend` output plus `key = "platform/azure/00-bootstrap.tfstate"`.

## By hand

Run once from a Global Administrator's workstation, then never again outside the pipeline. `setup_ips` lets the workstation in until the private endpoints exist (docs/guides/production.md section 3).

```bash
terraform init -backend=false && terraform apply -var 'setup_ips=["203.0.113.50"]'
terraform init -backend-config=backend.hcl -migrate-state
```

### Moving to least privilege (#220)

Once, by a person with Owner, in this order:

1. In 20-identity, forget the old admin grant so its next apply doesn't delete it: `terraform state rm 'azurerm_role_assignment.platform["admin_owner"]'`.
2. Here, adopt it: `terraform import azurerm_role_assignment.platform_admin_owner '<its ID from the Azure portal>'`, then `terraform apply`. This gives the deploy identity its new roles and removes its Owner.
3. Plan every Azure layer, 10 to 60 and a tenant, with the deploy identity. A missing role fails the plan; add it to `deploy_grantable_roles` and apply here again.

Rolling back is the reverse: put Owner back in `module.deploy` and apply here.

## Done when

`terraform init` works against remote state, and the pipeline signs in as both identities with no stored secret. Tested by `tests/bootstrap.tftest.hcl`.
