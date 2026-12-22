# policies/tooling

The landing zone builds the hooks for the group's tools, never the tools themselves (docs/spec/tooling.md, decision 0058).

| File | Holds |
| --- | --- |
| `connectors.yaml` | One identity per tool per cloud, trusted only by that vendor, and the server agents. Read by each cloud's `40-security/tooling.tf` |
| `capabilities.yaml` | Where each capability is hooked in per cloud, with its "done when". Checked by `scripts/check-capabilities.py` |

To add a tool: add it to `connectors.yaml` with its vendor's principal and the narrowest roles, map its capability in `capabilities.yaml`, and open one pull request. Replace the placeholder vendor IDs at onboarding.
