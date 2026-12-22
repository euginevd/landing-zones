# Requests

| Folder | Holds |
| --- | --- |
| `schemas/` | The JSON schema every request file must pass (`apiVersion: v1`) |
| `teams/` | One request file per app, named `<app>.yaml`. A tenant folder with no request fails the drift check, so decommission through the request before removing it |
| [`../tests/requests/`](../tests/requests/) | Test requests for Azure and Google Cloud, where no tenant runs yet. Checked and placed like the real ones, never vended |
| `placement/` | The placement policy as code |
| `archive/` | Requests for retired apps, moved here by `scripts/retire.py` once every environment has closed. Kept for the record; nothing reads them |
| `migrations/` | Brownfield migration waves and their status |

Requests can come from a ServiceNow form instead of a hand-written file; see [Connecting ServiceNow](../docs/guides/servicenow.md).
