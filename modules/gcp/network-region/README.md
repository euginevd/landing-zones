# gcp/network-region

One region of the GCP network: the hub subnet with flow logs, the fixed inbound DNS address, Cloud NAT per VPC, Cloud NGFW Enterprise endpoints in every zone associated with every VPC (or Palo Alto intercept associations), and the hybrid links: Dedicated Interconnect pairs with MACsec, and HA VPN with IKEv2 and AES-GCM-256, both joined to the NCC hub as spokes. VPN pre-shared keys and MACsec keys are loaded into Secret Manager by the network team, never into this repo.
