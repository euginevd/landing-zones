# 0017. Controls that live outside Terraform

- Status: accepted
- Date: 2026-12-19
- Area: AWS

## Decision

Enterprise Support, Savings Plans (bought centrally in org-management and shared across the org), AWS Security Incident Response membership, Direct Connect orders and AWS Interconnect - multicloud are set up by hand, once, and recorded here and in the runbooks. AWS Assurance replaces Audit Manager as the evidence source once the provider supports it. Route 53 record set protection uses CloudFormation until the provider has a native resource.

## Why

They are commercial agreements or one-off orders with no API in AWS provider 6.75.0, or no API at all. Everything with an API is in code.
