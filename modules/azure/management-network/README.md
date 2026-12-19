# azure/management-network

A small VNet per region that keeps the platform's own stores private (GR-03):

- Private endpoints for the Terraform state, log archive, forensics and cost accounts and the platform key vaults, registered in the central Private Link zones.
- A subnet for the pipeline's runners. Nothing can connect in to it.
- A security group on both subnets. Endpoints take HTTPS from the bank's network only.

The caller connects the VNet to the regional hub, so traffic from other networks goes through the hub firewall. Used by each region of `platform/azure/50-network`.
