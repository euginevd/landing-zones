# 0075. Detections as code

**Status:** Accepted, 23 December 2026

Puts into practice the "detection rules as code" line of [0040](0040-siem.md).

## Context

Decision 0040 says detection rules are reviewed and versioned like code, and that Sentinel alerts when a log source stops. There was one rule, written straight into Terraform with no test, and the log delivery checks lived only in a runbook. A rule that never fires looks the same as a quiet day, so a renamed table or a broken connector could stop detections without anyone knowing.

## Decision

Each Sentinel scheduled rule is a YAML file in `detections/`, in the shape of Microsoft's Azure-Sentinel analytic rule files (`queryFrequency: 1h`, `triggerOperator: gt`, `relevantTechniques`) plus an `owner`. `platform/azure/30-logging` creates one `azurerm_sentinel_alert_rule_scheduled` per file, named after the file. Values that must not be in a public repo, such as the break-glass object IDs, are template variables Terraform fills in from remote state.

Each rule ships with `<rule>.samples.yaml`: events that must trip it and events that must not. `scripts/check-detections.py` checks the schema (severity, MITRE tactic and technique, owner, durations Sentinel accepts) and then:

- runs rules written in a small KQL subset (`where`, `extend`, `project`, a union of subqueries) against their samples offline, so a pull request fails on a missed sample without a workspace;
- for every rule, writes the query over `datatable()` fixtures, each table renamed to `<table>_fixture` so real data can't leak in, and the live job runs those in a test Log Analytics workspace.

A samples file says which applies (`evaluate: offline` or `live`). The offline evaluator refuses KQL it doesn't implement rather than skip it.

Log delivery health becomes rules too: a source silent for an hour against its seven-day baseline, failures in the `SentinelHealth` table, and a canary rule for a monthly synthetic event from each cloud.

## Alternatives

- Rules in HCL, as before: no place for samples, and the query isn't testable without Terraform.
- Sentinel repositories (Sentinel pulling rules from GitHub): deploys outside the pipeline, with no plan, no policy gate and a stored connection.
- A full KQL engine offline (Kusto emulator): a heavier dependency for a handful of rules; the live job covers what the subset can't.

## Implications

- A new rule needs samples, a MITRE mapping and an owner before it merges.
- Offline evaluation is an approximation of KQL. It proves the samples and the rule agree on simple filters; only the live job proves the query runs in Sentinel. The checker reports which rules ran where.
- The live job needs a test workspace with no real data and a reader identity, and stays off until the owner switches it on (AGENTS.md rule 17).
- azurerm 5.16 has no sub-technique field, so rules map to parent techniques (T1562, not T1562.008).
- Sentinel's portal can still edit a rule; the next apply puts it back.
