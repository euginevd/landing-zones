# Incident response (AWS)

**Use when:** GuardDuty, Security Hub or Detective raises a high or critical finding, or anyone suspects a compromise.
**Who:** SecOps leads; SRE on call assists; break-glass only if normal access is gone.

1. Open an incident in ServiceNow and page SecOps. Severity follows the bank's incident standard.
2. Triage in Security Hub and Detective (sec-security-tooling). Engage AWS Security Incident Response for support on high and critical.
3. Contain through the pipeline where possible: a pull request that isolates the resource (quarantine security group, revoke sessions, disable keys). Use the `lz-break-glass` role only if the pipeline can't act in time; every use alarms.
4. Preserve evidence in sec-forensics: EBS snapshots shared to sec-forensics, memory captures and logs copied to `lz-forensics-<account>` (Object Lock, seven years). Never analyse in the affected account.
5. Eradicate and recover through pull requests, then confirm with a clean Security Hub check.
6. Notify: risk and compliance decide APRA notification (CPS 234 requires notice within 72 hours of a material incident) and OAIC for notifiable data breaches.
7. Post-incident review within five working days; fixes become issues, and lessons go into docs/lessons.md.
