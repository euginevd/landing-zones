# Incident response (Azure)

**Use when:** Defender for Cloud or Sentinel raises a high or critical incident, or anyone suspects a compromise.
**Who:** SecOps leads; SRE on call assists; break-glass only if normal access is gone.

1. Open an incident in ServiceNow and page SecOps. Severity follows the bank's incident standard.
2. Triage in Sentinel (`law-lz-sentinel-syd`, sec-security-tooling), with Defender XDR for identity and endpoint signals and Defender for AI services alerts for agents.
3. Contain through the pipeline where possible: a pull request that isolates the resource (NSG deny, disable the identity, revoke sessions). Use a break-glass account only if the pipeline can't act in time; every sign-in alerts.
4. Preserve evidence in sec-forensics: disk snapshots copied to `rg-lz-forensics-syd`, memory captures and logs to `arcvaultlzforensicssyd` (locked immutability, seven years). Never analyse in the affected subscription.
5. Eradicate and recover through pull requests, then confirm with a clean Defender for Cloud assessment.
6. Notify: risk and compliance decide APRA notification (CPS 234 requires notice within 72 hours of a material incident) and OAIC for notifiable data breaches.
7. Post-incident review within five working days; fixes become issues, and lessons go into docs/lessons.md.
