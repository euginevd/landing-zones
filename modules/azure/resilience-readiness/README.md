# azure/resilience-readiness

Readiness checks between DR tests for critical and important workloads ([resilience standard](../../../docs/standards/resilience.md)). Standard workloads get nothing.

- **Resiliency in Azure (Infrastructure Resiliency Manager):** a service group `sg-<app-env>` under the tenant's root service group, the workload's subscription as its member, and a goal assignment that requires zonal resiliency (`Microsoft.AzureResilienceManagement/goalAssignments@2026-10-01`, the GA API). The service group's goals page then shows which resources are zone resilient.
- **Detective check:** an audit assignment of the built-in initiative "[Preview]: Resources should be Zone Resilient" (`130fb88f-0fc9-4678-bfe1-31022d71c7d5`) on the subscription. Non-compliant resources show in Azure Policy compliance, and audit events go to the subscription's activity log, which the platform already sends to Sentinel.

What this doesn't cover:

- **RTO and RPO goals.** Regional recovery objectives exist only in preview goal APIs, which allow just 15 minutes, 1, 4 or 24 hours (so no 5-minute RPO). The GA API tracks zonal resiliency only. The tier's RTO and RPO stay in the blueprint's `dr` output, the backup policies and the DR test.
- **Service group criticality.** The `criticality` attribute's mapping to the portal's tiers isn't documented, so it isn't set.
- **Incidents.** No Sentinel analytics rule raises an incident on these audit events yet; that would be a platform change in `platform/azure/30-logging`.

The identity that applies the workload folder needs rights to create service groups under the root service group and to add the subscription as a member. Assigning goals needs Service Group Contributor or Azure Resilience Management Goals Contributor on the service group.

<!-- BEGIN_TF_DOCS -->
## Inputs

| Name | Description | Type | Default | Required |
| --- | --- | --- | --- | --- |
| `location` | Location for the policy assignment's metadata. | `string` | n/a | yes |
| `name` | Workload name, app-env: names the service group. | `string` | n/a | yes |
| `subscription_id` | The workload's subscription ID. | `string` | n/a | yes |
| `tenant_id` | Entra tenant ID; also the root service group's ID. | `string` | n/a | yes |
| `tier` | Backup tier: tier-critical, tier-important or tier-standard. Only critical and important are checked. | `string` | n/a | yes |
| `tags` | Mandatory tags. | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
| --- | --- |
| `enabled` | True when the tier is checked: critical and important. |
| `service_group` | Service group the subscription joins, its zonal goal, and the subscription it holds (null for lower tiers). |
| `zone_resilience_audit` | Policy assignment that audits zone resilience in the subscription (null for lower tiers). |
<!-- END_TF_DOCS -->
