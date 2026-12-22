# Agent rules

- Infrastructure goes in `infra/`, app code in `app/`. Every resource carries the seven mandatory tags.
- Use the landing zone's blueprints and modules; don't create networks, IAM users or public endpoints.
- On AWS, make IAM roles only with the landing zone's `app-role` module, which attaches the vended boundary. Never attach admin policies or allow `*` on `*`.
- Never commit secrets, `.tfvars` with real values, or state.
- Changes reach the cloud only through the pipeline. Don't run `terraform apply` yourself.
