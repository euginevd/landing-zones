# base/aws/egress

Shared blueprint base, egress part: runs in infra-network and adds the app's network to the lists the hub firewall lets out to its approved destinations (decision aws/0033), removed on decommission. Vending calls it only when the request has `internet: approved`.

The base overview is in [../../README.md](../../README.md).

<!-- BEGIN_TF_DOCS -->
## Inputs

| Name | Description | Type | Default | Required |
| --- | --- | --- | --- | --- |
| `account_name` | Account name, app-env. Labels the entries. | `string` | n/a | yes |
| `cidr` | The app's VPC range (from the workload part). | `string` | n/a | yes |
| `destinations` | Approved destinations from the request, for example microsoft-sign-in and github. | `set(string)` | n/a | yes |
| `region` | Region folder this tenant folder is for: sydney, melbourne or singapore. | `string` | n/a | yes |
| `decommission` | True closes the route (step 2 of decommissioning). | `bool` | `false` | no |
| `home_region` | Home region. | `string` | `"ap-southeast-2"` | no |
| `state_bucket` | Platform state bucket. | `string` | `"reef-lz-tfstate-syd"` | no |

## Outputs

| Name | Description |
| --- | --- |
| `destinations` | Destinations the app's network can reach. |
<!-- END_TF_DOCS -->
