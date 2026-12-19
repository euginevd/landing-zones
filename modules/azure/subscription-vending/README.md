# azure/subscription-vending

One team subscription from a request file (docs/spec/azure.md section 9), built on Microsoft's `Azure/avm-ptn-alz-sub-vending/azure`:

- Subscription alias in Corp, or Online for an approved internet-facing app.
- A VNet with its range from the AVNM IPAM pool for the environment, connected to the regional hub with routing intent, so internet, on-premises and spoke-to-spoke traffic goes through the hub firewall. Private endpoint traffic inside the VNet and the provider's own traffic don't (docs/spec/network.md section 4).
- A deploy identity per team that trusts only the team repo's GitHub environments, with Contributor and a conditioned RBAC admin role that can grant only listed data roles to service principals.
- Reader for the team's Entra group, and a monthly budget with alerts at 80% and 100% actual and 100% forecast.

Decommissioning runs in steps from one field, `decommission = "YYYY-MM-DD"`: the subscription moves to Decommissioned, its VNet leaves the hub, and every role assignment but the platform's goes (steps 1 and 2). Logs stay where they are (step 3). After `hold_days` (30) the next pipeline run cancels it (step 4); Azure deletes it about 90 days later. ServiceNow and the request archive are step 5, in the pipeline.
