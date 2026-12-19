---
type: runbook
owner: security operations
status: current
last-reviewed: 2026-12-19
---

# Incident response

| | |
| --- | --- |
| Use when | A high or critical finding from the cloud's security services or Sentinel, Model Armor blocking repeat attacks on an agent, or anyone suspecting a compromise |
| Who | SecOps leads, SRE on call assists, break-glass only if normal access is gone |

## Steps

1. Open an incident in ServiceNow and page SecOps. Severity follows the bank's incident standard.
2. Triage, contain and preserve evidence with the cloud's tools:

   | Step | AWS | Azure | GCP |
   | --- | --- | --- | --- |
   | Triage | Security Hub and Detective in sec-security-tooling. Engage AWS Security Incident Response for high and critical | Sentinel (`law-lz-sentinel-syd`), with Defender XDR for identity and endpoints and Defender for AI services for agents | Sentinel, fed by SCC and the org log sink; SCC's attack path view and AI protection findings |
   | Contain (by pull request) | Quarantine security group, revoke sessions, disable keys | NSG deny, disable the identity, revoke sessions | Firewall deny, disable the service account, remove the project from its Agent Gateway |
   | Break-glass, only if the pipeline can't act in time | `lz-break-glass` role; every use alarms | Break-glass account; every sign-in alerts | Break-glass account; every sign-in alerts |
   | Evidence, in sec-forensics | EBS snapshots shared to sec-forensics; memory and logs to `lz-forensics-<account>` (Object Lock, seven years) | Disk snapshots to `rg-lz-forensics-syd`; memory and logs to `banklzforensicssyd` (locked, seven years) | Disk snapshots to the forensics project; memory and logs to `bank-sec-forensics-evidence` (locked, seven years) |

3. Never analyse in the affected account, subscription or project.
4. Eradicate and recover through pull requests.
5. Notify: risk and compliance decide on APRA notice (CPS 234: within 72 hours of a material incident) and OAIC for notifiable data breaches.

## Verify

A clean Security Hub check (AWS), Defender for Cloud assessment (Azure) or SCC posture (GCP).

## After

A post-incident review within five working days. Fixes become issues, and lessons go in [docs/lessons.md](../lessons.md). For a misbehaving agent, see also the [AI kill switch](ai-kill-switch.md).
