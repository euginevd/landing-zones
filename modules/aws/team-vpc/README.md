# team-vpc

A team's private VPC, built in the team's own account when its request asks for one (`network.vpc: true`).

| Piece | What it does |
| --- | --- |
| VPC | Takes a free range, /22 by default, from the IPAM pool for its region and segment |
| Private subnets | One per availability zone: three for critical workloads, two for the rest |
| Gateway endpoints | S3 and DynamoDB, so that traffic stays in the VPC |
| Cloud WAN attachment | Joins the `prod` or `nonprod` segment through its `segment` tag |
| Routes | Only the private ranges it's given. No internet gateway, NAT or default route (GR-02) |
| Route 53 Profile | The hub's private hosted zones and forwarding rules, so the shared interface endpoints resolve |
| Flow logs | All traffic, to Log Archive |

The prod segment needs the network team to accept each new attachment. On a first prod apply, accept it in Network Manager and run the apply again if the routes fail.

The module adds no security groups beyond locking the default one. Those belong to the app.
