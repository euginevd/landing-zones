---
status: accepted
date: 2026-12-19
owner: network team
clouds: gcp
---

# 0006. Core network

## Context

GCP needs a routed network to match Cloud WAN and Virtual WAN.

## Decision

Network Connectivity Center hub with a Shared VPC spoke per environment.

Google’s Cross-Cloud Network design, mirroring Cloud WAN and Virtual WAN.

## Consequences

- One routing model, mirroring Cloud WAN and Virtual WAN.
