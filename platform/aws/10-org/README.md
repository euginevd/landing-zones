# AWS 10-org

OUs, platform accounts and delegated administrators (docs/spec/aws.md section 2).

```
Root
├── Security          sec-log-archive, sec-security-tooling, sec-backup-vault, sec-backup-admin, sec-forensics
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

Every OU is registered with Control Tower through the AWSControlTowerBaseline. Done when: the OUs exist in code, are registered with Control Tower, and show no drift (`tests/org.tftest.hcl`).
