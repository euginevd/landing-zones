# AWS 10-org

OUs, platform accounts, delegated administrators and cost tracking. Spec: docs/spec/aws.md section 2.

## What it builds

```
Root
├── Security          sec-log-archive, sec-security-tooling, sec-backup-vault, sec-backup-admin, sec-forensics, sec-recovery
├── Infrastructure    infra-identity, infra-network, infra-shared-services, infra-ai-platform, infra-observability
├── Workloads
│   ├── Prod
│   └── NonProd
├── Sandbox
├── Policy Staging
├── Exceptions
├── Transitional
└── Suspended
```

| File | What it does |
| --- | --- |
| `main.tf` | The OUs, platform accounts and delegated administrators |
| `control_tower.tf` | Registers every OU with Control Tower through the AWSControlTowerBaseline |
| `cost.tf` | Cost allocation tags, a cost category per cost centre, anomaly alerts, an org budget and CUR 2.0 |

## State and regions

One state, global.

## By hand

None.

## Done when

The OUs exist in code, are registered with Control Tower, and show no drift. Tested by `tests/org.tftest.hcl`.
