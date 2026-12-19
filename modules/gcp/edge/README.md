# gcp/edge

Central ingress for GCP (docs/spec/gcp.md section 7), in infra-network.

- A global external Application Load Balancer with Google-managed certificates and a modern TLS 1.2 policy. Each public app gets a host rule and a backend that reaches the team's service through a Private Service Connect NEG, so team projects never take traffic directly.
- Cloud Armor on every backend: OWASP preconfigured rules, rate limiting per client IP, and Adaptive Protection.
- A Security Health Analytics custom module flags any external backend service without Cloud Armor as a high finding, which reaches Sentinel. Direct ingress is an approved exception that still needs Cloud Armor.

<!-- BEGIN_TF_DOCS -->
## Inputs

| Name | Description | Type | Default | Required |
| --- | --- | --- | --- | --- |
| `hub_network` | Hub VPC ID, where the PSC NEGs sit. | `string` | n/a | yes |
| `hub_subnets` | GCP region => hub subnet ID. | `map(string)` | n/a | yes |
| `labels` | Labels. | `map(string)` | n/a | yes |
| `org_id` | Organisation ID, for the detective check. | `string` | n/a | yes |
| `project_id` | infra-network, which holds the central load balancer. | `string` | n/a | yes |
| `apps` | Public apps: name => hostnames and the team's Private Service Connect service attachment (region and URI). | `map(…)` | `{}` | no |

## Outputs

| Name | Description |
| --- | --- |
| `address` | Global anycast IP of the central load balancer. |
| `apps` | App => backend service and its Cloud Armor policy. |
| `unprotected_check` | The SCC custom module that flags backends without Cloud Armor. |
| `waf` | Cloud Armor policy: preconfigured rules and adaptive protection. |
<!-- END_TF_DOCS -->
