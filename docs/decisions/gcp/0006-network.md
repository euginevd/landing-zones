# 0006. Core network

**Status:** Accepted, 19 December 2026

## Context

GCP needs a routed network to match Cloud WAN and Virtual WAN.

## Decision

Network Connectivity Center hub with a Shared VPC spoke per environment.

## Rationale

Google’s Cross-Cloud Network design, mirroring Cloud WAN and Virtual WAN.

## Implications

- One routing model, mirroring Cloud WAN and Virtual WAN.
