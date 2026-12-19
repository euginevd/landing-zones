# AWS 60-transitional

Brownfield intake: existing accounts come in here and move to Workloads once they're ready. Spec: docs/spec/aws.md section 10.

## What it builds

| Piece | What it does |
| --- | --- |
| Import | Each account in a wave file under `requests/migrations/` is imported once it has accepted the organisation invitation |
| Transitional OU | Not registered with Control Tower and no pipeline-only SCP: detective controls only, plus the root baseline that keeps logging on. Security Lake collects its logs from day one |
| Move | When the adoption report marks an account `moved`, the plan moves it to its Workloads OU, where Control Tower enrols it and every preventive guardrail applies |
| Move check | A precondition stops the move, naming each blocker, unless IaC adoption is at least 95%, there are no long-lived keys, local users or critical findings, logs are central, and every exception it relies on is in the register and unexpired |

## State and regions

One state, global.

## By hand

Each account owner accepts the organisation invitation.

## Done when

A sample existing account moves from Transitional to Workloads with no guardrail failures. Tested by `tests/transitional.tftest.hcl`.
