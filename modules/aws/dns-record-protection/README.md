# aws/dns-record-protection

Turns on Route 53 record set protection for prod records, so they can't be changed or deleted until the protection is removed. AWS provider 6.75.0 has no resource for it, so this wraps the `AWS::Route53::RecordSetProtection` CloudFormation resource. Swap to the native resource when the provider adds it.

<!-- BEGIN_TF_DOCS -->
## Inputs

| Name | Description | Type | Default | Required |
| --- | --- | --- | --- | --- |
| `name` | Stack name. | `string` | n/a | yes |
| `records` | Prod record sets to protect from change and deletion. | `list(…)` | n/a | yes |

## Outputs

| Name | Description |
| --- | --- |
| `protected` | Protected records as zone\|name\|type. |
<!-- END_TF_DOCS -->
