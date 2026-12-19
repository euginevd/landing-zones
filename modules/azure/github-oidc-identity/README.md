# azure/github-oidc-identity

A user-assigned managed identity that GitHub Actions signs in as through OIDC, with no client secret. Each federated credential trusts one exact subject in one repo, since Entra doesn't allow wildcards. Used for the platform plan and deploy identities and for every team's deploy identity at vending.
