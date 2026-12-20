# 0061. Privileged access management (PAM): session recording

Dated 20 December 2026.

## Context

Cloud audit logs show that someone opened a session on a server, not what they did inside it. CPS 234 expects privileged access to be monitored, and investigators need the record. Session Manager is already on for every EC2 instance (`platform/aws/40-security/operations.tf`), but nothing records the sessions.

## What banks use

Most Australian banks record admin sessions in their PAM tool, usually CyberArk or BeyondTrust. The tool brokers the session, records it, and keeps it with the vaulted credentials and approvals, the same way on premises and in every cloud.

## Cloud-native options

| Cloud | Option | Limits |
| --- | --- | --- |
| AWS | Session Manager logging to S3 or CloudWatch, set in the account's Session Manager preferences | Shell sessions only; port forwarding and RDP through it aren't recorded |
| Azure | Azure Bastion session recording to a storage account | Premium SKU only; browser sessions only, not the native client |
| GCP | IAP TCP forwarding with OS Login | Logs who connected and when, not what was typed; no native recording |

## Decision

BeyondTrust records every interactive admin session on a server in every cloud ([0043](0043-pam.md)), and keeps the recordings seven years with the logs ([0034](0034-retention.md)).

One tool gives the same record in all three clouds and on premises, and GCP has no native recording to fall back on. The landing zone doesn't build Session Manager logging or Bastion recording.

## Consequences

- Until BeyondTrust is onboarded, server sessions aren't recorded. Session Manager and IAP still log who connected. That gap goes in the adoption risk register.
- Admins reach servers through BeyondTrust, not straight through Session Manager, Bastion or IAP. Direct access should be kept for break-glass.
- Checked at adoption through the `pam` row in `policies/tooling/capabilities.yaml`.

## Alternatives

- Native recording in each cloud. AWS and Azure could do it, but GCP can't, so the record would differ by cloud and sit outside the PAM tool. Turned down.
- CyberArk instead of BeyondTrust. An equal fit, already named in [0043](0043-pam.md).
