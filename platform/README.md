# Platform

Shared layers per cloud, owned by the platform team, applied in number order. Each cloud has its own overview and layer diagram: [AWS](aws/), [Azure](azure/), [Google Cloud](gcp/).

| Layer | Builds |
| --- | --- |
| `00-bootstrap` | State, pipeline identities, OIDC trust (run once by hand) |
| `10-org` | OUs, management groups, folders |
| `20-identity` | Entra ID federation, access, break-glass |
| `30-logging` | Central logs, per region |
| `40-security` | Guardrails, security services, backup |
| `50-network` | IP plan, core network, inspection, hybrid links, edge, per region |
| `60-transitional` | Brownfield intake |

`shared/` holds the cross-cloud hooks: Entra groups, GitHub settings, and the Wiz, Sentinel and Panorama connections. Every leaf folder is one state.
