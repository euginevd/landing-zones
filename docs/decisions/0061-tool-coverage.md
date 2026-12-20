# 0061. Covered by enterprise tools

Dated 20 December 2026.

## Context

A review of an older AWS reference landing zone turned up six items. Four are controls it builds natively: an org-wide asset index, findings routed to a person, admin session recording, and alarms when a log source goes quiet. A bank normally gets these from the enterprise tools it already buys, and building them natively in three clouds would duplicate those tools and drift from them.

## Decision

The landing zone doesn't build these four. Each one is the job of a tool already chosen, and the tool must do the following before the landing zone goes live.

| Control | Tool | The tool must |
| --- | --- | --- |
| Asset inventory | Wiz ([0039](0039-cnapp.md)) | See every account, subscription and project, including ones vended later, so coverage checks run against a full list, not one someone keeps by hand. |
| Findings reach a person | Wiz and Sentinel ([0039](0039-cnapp.md), [0040](0040-siem.md)), ticketed in ServiceNow | Page on-call for critical findings, and for root, break-glass or log tampering at any severity. Queue the rest as tickets with an owner. A finding that only sits on a dashboard doesn't count. |
| Admin session recording | BeyondTrust ([0043](0043-pam.md)) | Record every interactive admin session on a server, in every cloud, and keep the recordings as long as the logs. |
| Log sources going quiet | Sentinel data connector health ([0040](0040-siem.md)) | Alert when any cloud log source stops arriving for an hour. |

Who watches the SIEM: Sentinel can't alert on its own intake breaking, because the alert would come through the thing that's broken. One check has to sit outside it. A Datadog monitor ([0053](0053-observability.md)) on Sentinel ingestion per source does that, and pages the platform on-call rather than the SOC.

These map to CPS 234 (incident detection and notice to APRA within 72 hours, privileged access monitoring) and the ISM logging and monitoring controls already in the [control matrix](../standards/control-matrix.md).

The same review turned up two more items, and neither is needed:

- Matching retention on the cross-Region log copy. Already covered: Security Lake replicates Sydney into the Melbourne data lake, which has the same expiry and Object Lock.
- IRAP security plans (system security plan, risk plan, monitoring plan, incident response plan). The bank answers to APRA, not IRAP. The control matrix maps to CPS 234, CPS 230 and the ISM, and the incident response runbook covers the rest.

## Consequences

- Nothing new to build or run in the landing zone; the checks happen at adoption ([capabilities.yaml](../../policies/tooling/capabilities.yaml), [log delivery health](../runbooks/log-delivery-health.md)).
- Until each tool is onboarded and meets its row above, these controls are gaps, and go in the adoption risk register.
- The check outside the SIEM is the one item a SIEM rollout tends to skip.

## Alternatives

- Build them natively in each cloud: Resource Explorer, Resource Graph and Cloud Asset Inventory; EventBridge, Defender and SCC notifications; Session Manager and Bastion recording; CloudWatch and Azure Monitor alarms. Turned down as three copies of what the tools already do.
