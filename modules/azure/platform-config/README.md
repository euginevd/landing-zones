# azure/platform-config

Constants for the Azure platform: tenant, platform subscriptions, regions, management group IDs (live or `bank-canary`) and the state backend. No resources, so every layer reads the same values without remote state.

```hcl
module "config" {
  source = "../../../modules/azure/platform-config"
}
```

The IDs are fictional. Swap them when adopting the repo (see [docs/guides/production.md](../../../docs/guides/production.md)).
