# GCP 10-org

Folders and platform projects (docs/spec/gcp.md section 2), by environment as in Google's enterprise foundations blueprint: Common, Network, Production, Nonproduction, Development and Sandbox, plus Policy Staging, Transitional and Decommissioned. Bootstrap comes from `00-bootstrap`.

- Platform projects in Common and Network, each with no default network, the APIs it needs, the eight labels, deletion protection and a lien.
- Project, folder and billing account creation bound authoritatively to the deploy service account only, which removes the domain-wide project creator grant Google adds to new organisations.
- Essential contacts by category.
