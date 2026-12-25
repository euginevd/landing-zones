# base/aws/firewall

Shared blueprint base, firewall part: runs in infra-network and adds the app's network to the hub firewall's lists, removed on decommission. Vending calls it when the request has `internet: approved` (the destinations it may reach, decision aws/0033) or `onPrem: true` (on-premises may reach it on 443, decision aws/0034).

The base overview is in [../../README.md](../../README.md).

<!-- BEGIN_TF_DOCS -->
## Inputs

| Name | Description | Type | Default | Required |
| --- | --- | --- | --- | --- |
| `account_name` | Account name, app-env. Labels the entries. | `string` | n/a | yes |
| `cidr` | The app's VPC range (from the workload part). | `string` | n/a | yes |
| `destinations` | Approved destinations from the request, for example microsoft-sign-in and github. | `set(string)` | `[]` | no |
| `region` | Region folder this tenant folder is for: sydney, melbourne or singapore. | `string` | n/a | yes |
| `on_prem` | Lets the on-premises networks reach the app on 443. From the request's network.onPrem. | `bool` | `false` | no |
| `decommission` | True takes the app off every list (step 2 of decommissioning). | `bool` | `false` | no |
| `home_region` | Home region. | `string` | `"ap-southeast-2"` | no |
| `state_bucket` | Platform state bucket. | `string` | `"reef-lz-tfstate-syd"` | no |

## Outputs

| Name | Description |
| --- | --- |
| `lists` | Hub firewall lists the app's network is on: approved destinations by name, and on-premises. |
<!-- END_TF_DOCS -->
