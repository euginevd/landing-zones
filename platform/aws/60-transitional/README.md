# AWS 60-transitional

Brownfield intake. Each account in a wave file under `requests/migrations/` is imported (once it has accepted the organisation invitation) and kept in the Transitional OU, which isn't registered with Control Tower and has no pipeline-only SCP: detective controls only, plus the root-level baseline that keeps logging on. Security Lake collects its logs from day one.

When the adoption report marks an account `moved`, the plan moves it to its Workloads OU, where automatic enrolment brings it into Control Tower and every preventive guardrail applies. A precondition stops the move, naming each blocker, unless IaC adoption is at least 95%, there are no long-lived keys, local users or critical findings, logs are central, and every exception it relies on is in the register and unexpired.

Done when: a sample existing account moves from Transitional to Workloads with no guardrail failures.
