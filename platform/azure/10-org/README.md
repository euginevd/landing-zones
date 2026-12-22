# Azure 10-org

The ALZ management group hierarchy, from `Azure/avm-ptn-alz/azurerm` and the Azure Landing Zones Library (`platform/alz` at `2026.12.1`), extended by the group's library in [`../lib`](../lib). Spec: docs/spec/azure.md section 2.

## What it builds

```
Tenant root
├── reef                      allowed regions, required tags
│   ├── Platform
│   │   ├── Management        infra-management
│   │   ├── Connectivity      infra-connectivity
│   │   ├── Identity          infra-identity
│   │   └── Security          sec-security-tooling, sec-forensics, sec-recovery
│   ├── Landing zones
│   │   ├── Corp              private team subscriptions, infra-ai-platform
│   │   └── Online            approved internet-facing apps
│   ├── Sandbox
│   ├── Decommissioned
│   └── Transitional          group addition
└── reef-canary               same shape, for policy testing
```

| Piece | What it does |
| --- | --- |
| Hierarchy | Management groups only (`hierarchy_only` archetype). `40-security` assigns the ALZ policy archetypes once the logging and network resources they point at exist |
| `reef-canary` | Mirrors the live hierarchy; `scripts/azure/check-alz-lib.py` checks it in `scripts/policy-test.sh` |
| Hierarchy settings | Only the deploy identity can create management groups, and new subscriptions land in Decommissioned until vending places them |

No Prod and NonProd management groups, on purpose (decision azure/0003). AVM telemetry is off.

## State and regions

One state, tenant-wide.

## By hand

None.

## Done when

The hierarchy exists in code, the canary copy matches it, and no one but the pipeline can create a management group. Tested by `tests/org.tftest.hcl`, which replaces the ALZ module with what it would create from the library files, because the `alz` provider has to call Azure to resolve built-in policies.
