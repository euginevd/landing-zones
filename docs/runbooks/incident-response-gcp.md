# Incident response (GCP)

**Use when:** Security Command Center or Sentinel raises a high or critical finding, Model Armor blocks repeat attacks on an agent, or anyone suspects a compromise.
**Who:** SecOps leads; SRE on call assists; break-glass only if normal access is gone.

1. Open an incident in ServiceNow and page SecOps. Severity follows the bank's incident standard.
2. Triage in Sentinel, which receives SCC findings and the org log sink from `30-logging`; use SCC's attack path view and AI protection findings for agents and models.
3. Contain through the pipeline where possible: a pull request that isolates the resource (firewall deny, disable the service account, remove the project from its Agent Gateway). Use a break-glass account only if the pipeline can't act in time; every sign-in alerts.
4. Preserve evidence in sec-forensics: disk snapshots copied into the forensics project, logs and memory captures to `bank-sec-forensics-evidence` (locked retention, seven years). Never analyse in the affected project.
5. Eradicate and recover through pull requests, then confirm with a clean SCC posture.
6. Notify: risk and compliance decide APRA notification (CPS 234 requires notice within 72 hours of a material incident) and OAIC for notifiable data breaches.
7. Post-incident review within five working days; fixes become issues, and lessons go into docs/lessons.md.
