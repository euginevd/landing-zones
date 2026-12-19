# GCP 60-transitional

Brownfield intake: existing projects come in here and move to their environment folder once they're ready. Spec: docs/spec/gcp.md section 10.

## What it builds

| Piece | What it does |
| --- | --- |
| Import | Each project in a GCP wave file under `requests/migrations/` is imported and kept in the Transitional folder |
| Transitional folder | Every org-wide guardrail is reset and re-stated as a dry-run policy, so violations show in Policy Intelligence without blocking the team. It isn't under the GR-05 deny policy, and the org log sinks collect its logs from day one |
| Move | When the adoption report marks a project `moved`, the plan moves it to its environment folder, where every guardrail is enforced |
| Move check | A precondition stops the move, naming each blocker, unless IaC adoption is at least 95%, there are no service account keys, non-federated accounts or critical findings, logs are central, and every exception it relies on is in the register and unexpired |

## State and regions

One state, organisation-wide.

## By hand

None.

## Done when

A sample existing project moves from Transitional to Production with no policy failures. Tested by `tests/transitional.tftest.hcl`.
