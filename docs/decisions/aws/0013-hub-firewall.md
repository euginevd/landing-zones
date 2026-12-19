# 0013. Hub firewall ownership

- Status: accepted
- Date: 2026-12-19
- Area: AWS

## Decision

The inspection firewall in each hub is built by Terraform (50-network), not by Firewall Manager. Firewall Manager carries WAF, Shield Advanced, security group and DNS Firewall policies. Palo Alto Cloud NGFW rulestacks are managed from Panorama.

## Why

Hub routes need the firewall endpoint IDs, which Terraform only has if it owns the firewall. Keeping one owner per firewall avoids drift between two tools.
