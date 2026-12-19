# Requests

| Folder | Holds |
| --- | --- |
| `schemas/` | The JSON schema every request file must pass (`apiVersion: v1`) |
| `teams/` | One request file per app, named `<app>.yaml`. A tenant folder with no request fails the drift check, so decommission through the request before removing it |
| `placement/` | The placement policy as code |
| `migrations/` | Brownfield migration waves and their status |
