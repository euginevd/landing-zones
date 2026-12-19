# azure/network-core

The global half of the Azure network (docs/spec/azure.md section 6), applied once from `platform/azure/50-network/sydney`:

- One Standard Virtual WAN; each region's secured hub comes from `azure/network-hub`.
- The DDoS Network Protection plan and the central Private Link DNS zones, named as the ALZ policy defaults expect, plus `azure.bank.internal`.
- Azure Virtual Network Manager scoped to the bank root: IPAM pools for Azure's /11, each region's /13 and each environment's /15, a network group every landing zone VNet joins by policy, and security admin rules that deny high-risk ports from the internet and nonprod-to-prod traffic, which team NSGs can't override.
