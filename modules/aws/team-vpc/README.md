# aws/team-vpc

A team's private VPC, built in the team's own account when its request asks for one (`network.vpc: true`).

| Piece | What it does |
| --- | --- |
| VPC | Takes a free range, /22 by default, from the IPAM pool for its region and segment |
| Private subnets | One per availability zone: three for critical workloads, two for the rest |
| Gateway endpoints | S3 and DynamoDB, so that traffic stays in the VPC |
| Cloud WAN attachment | Joins the `prod` or `nonprod` segment through its `segment` tag |
| Routes | Only the private ranges it's given. No internet gateway or NAT (GR-02). A default route to the hub only with `approved_egress` |
| Route 53 Profile | The hub's private hosted zones and forwarding rules, so the shared interface endpoints resolve |
| Flow logs | All traffic, to Log Archive |

The prod segment needs the network team to accept each new attachment. On a first prod apply, accept it in Network Manager and run the apply again if the routes fail.

The module adds no security groups beyond locking the default one. Those belong to the app.

<!-- BEGIN_TF_DOCS -->
## Inputs

| Name | Description | Type | Default | Required |
| --- | --- | --- | --- | --- |
| `core_network_arn` | Cloud WAN core network ARN, for routes. | `string` | n/a | yes |
| `core_network_id` | Cloud WAN core network ID. | `string` | n/a | yes |
| `dns_profile_id` | The region's shared Route 53 Profile. | `string` | n/a | yes |
| `flow_log_bucket_arn` | Log Archive bucket for VPC flow logs in this region. | `string` | n/a | yes |
| `ipam_pool_id` | IPAM pool for the region and segment. | `string` | n/a | yes |
| `name` | VPC name, app-env-region-vpc. | `string` | n/a | yes |
| `region` | AWS region. | `string` | n/a | yes |
| `route_cidrs` | Private ranges to route to the core network. | `list(string)` | n/a | yes |
| `segment` | Cloud WAN segment the VPC joins, and the IPAM pool's required tag value: prod or nonprod. | `string` | n/a | yes |
| `tags` | Mandatory tags. | `map(string)` | n/a | yes |
| `approved_egress` | Adds a default route to the core network, so the hub firewall can pass the destinations approved for the app. Still no internet gateway or NAT here. | `bool` | `false` | no |
| `attached` | False detaches the VPC from the core network and the hub's DNS profile (step 2 of decommissioning). | `bool` | `true` | no |
| `az_count` | Availability zones: three for critical workloads, two for the rest. | `number` | `2` | no |
| `netmask_length` | VPC size. The pools allow /18 to /26. | `number` | `22` | no |

## Outputs

| Name | Description |
| --- | --- |
| `attachment_state` | Cloud WAN attachment state. Prod waits on the network team's acceptance. |
| `cidr` | Range IPAM gave the VPC. |
| `subnet_ids` | Private subnet IDs, one per availability zone. |
| `vpc_id` | VPC ID. |
<!-- END_TF_DOCS -->
