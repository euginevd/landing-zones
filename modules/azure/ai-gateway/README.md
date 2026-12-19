# azure/ai-gateway

The shared AI gateway in infra-ai-platform, after Microsoft's AI Landing Zone and the baseline Foundry architecture.

- API Management Premium in internal VNet mode, zone-redundant, with old TLS and ciphers off. Its hostnames resolve through a private `azure-api.net` zone linked to the regional resolver.
- One AI Services account per Australian region (Australia East and Southeast): no keys, no public access, outbound restricted, customer-managed keys from a premium Key Vault, private endpoints in the central Private Link zones.
- Every deployment is regional (`Standard` or `ProvisionedManaged`) and sits behind the `lz-default` Content Safety policy: hate, sexual, violence and self-harm filtered both ways, prompt shields for jailbreaks and indirect attacks, and protected material.
- The API policy validates the caller's Entra token, maps its client ID to a team, refuses deployments the team isn't approved for, applies the team's token limit, emits token metrics by team and deployment, and calls the models with the gateway's managed identity. Throttling or errors in one region fail over to the other.
- Logs and metrics go to the operations workspace; Defender for AI services is on for the subscription.

Model availability changes often. Check that a model has a regional Standard deployment in both regions before adding it, and add it to GR-13 first.
