# Azure 10-org

The ALZ management group hierarchy from `Azure/avm-ptn-alz/azurerm` and the Azure Landing Zones Library (`platform/alz` at `2026.12.1`), extended by the bank's own library in [`../lib`](../lib) (docs/spec/azure.md section 2).

```
Tenant root
├── bank                      allowed regions, required tags
│   ├── Platform
│   │   ├── Management        infra-management
│   │   ├── Connectivity      infra-connectivity
│   │   ├── Identity          infra-identity
│   │   └── Security          sec-security-tooling, sec-forensics
│   ├── Landing zones
│   │   ├── Corp              private team subscriptions, infra-ai-platform
│   │   └── Online            approved internet-facing apps
│   ├── Sandbox
│   ├── Decommissioned
│   └── Transitional          bank addition
└── bank-canary               same shape, for policy testing
```

- This layer builds the hierarchy only (`hierarchy_only` archetype). ALZ policy archetypes are assigned by `40-security` once the logging and network resources they point at exist, using the `bank` architecture with `exists: true`.
- No Prod and NonProd management groups, on purpose (decision azure/0003).
- `bank-canary` mirrors the live hierarchy; `scripts/azure/check-alz-lib.py` checks that in `scripts/policy-test.sh`.
- Hierarchy settings: only principals with management group write access (the deploy identity) can create management groups, and new subscriptions land in Decommissioned, where nothing can be built, until vending places them.
- AVM telemetry is off.

Tests replace the ALZ module with what it would create from the library files, because the `alz` provider has to call Azure to resolve built-in policies.
