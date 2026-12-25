# 0013. Hub firewall

**Status:** Accepted, 19 December 2026

## Context

Terraform and Firewall Manager could both manage the hub firewall.

## Decision

The inspection firewall in each hub is built by Terraform (50-network), not by Firewall Manager. Firewall Manager carries WAF, Shield Advanced, security group and DNS Firewall policies. Palo Alto Cloud NGFW rulestacks are managed from Panorama.

## Rationale

Hub routes need the firewall endpoint IDs, which Terraform only has if it owns the firewall. Keeping one owner per firewall avoids drift between two tools.

## Implications

- One owner per firewall, so no drift between tools.
