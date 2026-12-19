# aws/external-key-store

A KMS external key store (XKS) and key for restricted data, with key material held in the bank's Thales HSMs behind a CipherTrust XKS proxy reached through a VPC endpoint service. The proxy credential is passed in by the pipeline from Secrets Manager and is sensitive in state. Wired into a tenant once the bank's proxy exists; until then restricted accounts use customer-managed KMS keys.

<!-- BEGIN_TF_DOCS -->
## Inputs

| Name | Description | Type | Default | Required |
| --- | --- | --- | --- | --- |
| `external_key_id` | ID of the key in the bank's HSM that backs the KMS key. | `string` | n/a | yes |
| `name` | Key store and key name, app-env. | `string` | n/a | yes |
| `proxy` | Thales CipherTrust XKS proxy, reached privately through a VPC endpoint service. | `object(…)` | n/a | yes |
| `proxy_credential` | SigV4 credential the proxy issues; passed in by the pipeline from Secrets Manager, never committed. | `object(…)` | n/a | yes |
| `region` | Region for the key store. | `string` | n/a | yes |

## Outputs

| Name | Description |
| --- | --- |
| `key_arn` | KMS key backed by the external key store. |
| `key_store_id` | Custom key store ID. |
<!-- END_TF_DOCS -->
