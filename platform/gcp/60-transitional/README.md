# GCP 60-transitional

Brownfield intake. Each project in a GCP wave file under `requests/migrations/` is imported and kept in the Transitional folder. There, every org-wide guardrail (managed and custom constraints) is reset and re-stated as a dry-run policy, so violations show in Policy Intelligence without blocking the team. The folder isn't under the GR-05 deny policy, and the org log sinks collect its logs from day one.

When the adoption report marks a project `moved`, the plan moves it to its environment folder, where every guardrail is enforced. A precondition stops the move, naming each blocker, unless IaC adoption is at least 95%, there are no service account keys, non-federated accounts or critical findings, logs are central, and every exception it relies on is in the register and unexpired.

Done when: a sample existing project moves from Transitional to Production with no policy failures.
