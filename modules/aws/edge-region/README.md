# aws/edge-region

Firewall Manager policies for one region, run from sec-security-tooling and scoped to the org root so accounts vended later are covered: WAF on ALBs and API Gateway, Shield Advanced on the critical tier, a security group audit that flags anything open to the internet, a common baseline group, and DNS Firewall (block list plus DNS Firewall Advanced) on every VPC. With `include_cloudfront`, it also adds the CloudFront WAF and Shield policies in us-east-1.

Palo Alto Cloud NGFW rulestacks are managed from Panorama (docs/spec/tooling.md), not here.

<!-- BEGIN_TF_DOCS -->
## Inputs

| Name | Description | Type | Default | Required |
| --- | --- | --- | --- | --- |
| `region` | AWS region these Firewall Manager policies cover. | `string` | n/a | yes |
| `region_code` | Short region code used in names. | `string` | n/a | yes |
| `root_id` | Organisation root ID; policies scope to the root so later accounts are covered too. | `string` | n/a | yes |
| `blocked_domains` | Domains blocked by DNS Firewall in every VPC, on top of DNS Firewall Advanced protections. | `list(string)` | see `variables.tf` | no |
| `critical_tag` | Tag that puts an internet-facing resource under Shield Advanced. | `map(string)` | `{"criticality": "critical"}` | no |
| `include_cloudfront` | Also create the CloudFront (global, us-east-1) WAF and Shield policies. Set once, in the home region. | `bool` | `false` | no |
| `waf_managed_rule_groups` | AWS managed rule groups in every web ACL, in order. | `list(string)` | see `variables.tf` | no |

## Outputs

| Name | Description |
| --- | --- |
| `dns_firewall_rule_group_id` | DNS Firewall rule group applied to every VPC. |
| `policy_ids` | Firewall Manager policy name => ID. |
<!-- END_TF_DOCS -->
