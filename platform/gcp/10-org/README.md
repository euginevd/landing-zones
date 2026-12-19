# GCP 10-org

Folders and platform projects, by environment as in Google's enterprise foundations blueprint. Spec: docs/spec/gcp.md section 2.

## What it builds

```
Organisation
├── Bootstrap          from 00-bootstrap
├── Common             platform projects
├── Network            hub and Shared VPC host projects
├── Production
├── Nonproduction
├── Development
├── Sandbox
├── Policy Staging
├── Transitional
└── Decommissioned
```

| Piece | What it does |
| --- | --- |
| Platform projects | In Common and Network, each with no default network, the APIs it needs, the eight labels, deletion protection and a lien |
| Creation rights | Project, folder and billing account creation bound authoritatively to the deploy service account only, which removes the domain-wide project creator grant Google adds to new organisations |
| Essential contacts | By category |

## State and regions

One state, organisation-wide.

## By hand

None.

## Done when

The folders exist in code, and no one but the pipeline can create a project. Tested by `tests/org.tftest.hcl`.
