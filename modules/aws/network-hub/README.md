# network-hub

One region's hub in infra-network: an inspection VPC (AWS Network Firewall or Palo Alto Cloud NGFW, NAT, the only internet gateway outside Sandbox), a shared endpoints VPC with interface endpoints and Route 53 Resolver endpoints, a Route 53 Profile shared with the org, Cloud WAN attachments, and hybrid links (Direct Connect with MACsec, VPN backup, IPsec to other clouds).

Hub VPCs are carved from the region's `shared` range in the IP plan: inspection gets the first /20, endpoints the second.
