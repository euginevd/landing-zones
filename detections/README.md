# Detections

Microsoft Sentinel scheduled rules as code (decisions [0040](../docs/decisions/0040-siem.md) and [0075](../docs/decisions/0075-detections-as-code.md)). `platform/azure/30-logging` creates one rule per YAML file in the Sentinel workspace; the file name is the rule's name there.

## A rule

`<rule>.yaml`, in the shape of Microsoft's Azure-Sentinel analytic rules, plus an owner:

| Field | Value |
| --- | --- |
| `name`, `description` | Display name, and what the SOC does when it fires |
| `owner` | The team that answers for the rule |
| `kind` | `Scheduled` |
| `severity` | `Informational`, `Low`, `Medium` or `High` |
| `queryFrequency`, `queryPeriod` | `5m` to `14d`; the frequency no longer than the period |
| `triggerOperator`, `triggerThreshold` | `gt`, `lt`, `eq` or `ne`, and a count of result rows |
| `tactics`, `relevantTechniques` | MITRE ATT&CK, at least one of each; techniques as `T1078` (no sub-techniques in azurerm 5.16) |
| `query` | KQL. `${break_glass_object_ids}` is filled in by Terraform; no real IDs in this folder |
| `entityMappings` | Optional; each column it maps must be in the query |

## Its samples

`<rule>.samples.yaml` lists the tables the query reads with their columns, events under `fire` that must trip the rule and events under `quiet` that must not, and sample values for any template variable. Times are relative (`now-2h`); `repeat` and `every` make a run of events. Use fictional IDs only.

`evaluate: offline` runs the rule against its samples in `scripts/check-detections.py` itself, for queries in its small subset (`where` with `==`, `!=`, `=~`, `!~`, `has`, `!has`, `in`, `!in`, `and`, `or`; `extend` with a string or a column; `project`; a union of subqueries). Anything else is `evaluate: live`: checked for structure here, and run only by the live job in a test workspace.

## Checks

```sh
python3 scripts/check-detections.py                 # schema, samples, offline evaluation
python3 scripts/check-detections.py --render out/   # each rule's queries over datatable() fixtures
python3 scripts/check-detections.py --live <id>     # run those in a test workspace (needs az login)
python3 tests/scripts/test_detections.py            # the checker's own tests
```

The `detections` workflow runs the first and last on pull requests, and the live job after them. It's built and off until the owner switches it on (AGENTS.md rule 17). The live job needs a Log Analytics workspace with no real data, a Log Analytics Reader identity trusted for the `detections-test` environment, and the `AZURE_DETECTIONS_CLIENT_ID` and `DETECTIONS_WORKSPACE_ID` variables.
