# Agent rules

- Infrastructure goes in `infra/`, app code in `app/`. Every resource carries the eight mandatory tags.
- Use the landing zone's blueprints and modules; don't create networks, IAM users or public endpoints.
- Never commit secrets, `.tfvars` with real values, or state.
- Changes reach the cloud only through the pipeline. Don't run `terraform apply` yourself.
