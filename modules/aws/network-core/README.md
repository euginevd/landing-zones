# network-core

Global network pieces in infra-network, created once from Sydney: IPAM with a pool per region and environment (shared to the matching OU through RAM), the Cloud WAN core network and its policy, and the Direct Connect gateway attached to the hybrid segment.

The core network is shared with the workload OUs through RAM, so team accounts can attach their own VPCs. Each pool requires a `segment` tag on any VPC that draws from it.

Segments: prod, nonprod, shared and hybrid. There are no `share` actions, so segments only meet through the inspection function group, and prod and nonprod never meet at all.
