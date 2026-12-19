# shared/entra

Cross-cloud identity hooks in Entra ID:

- The five platform groups (`cld-platform-admin`, `cld-sre`, `cld-cloudops`, `cld-security`, `cld-auditors`) as PIM for Groups privileged access groups. Each has an `-eligible` group managed by SailPoint; activation needs MFA, a justification, a ticket and approval, and lasts at most four hours.
- The pipeline's group-management app: federated with GitHub OIDC, no client secret, only `Group.Create`.

The Entra tenant itself, MFA and conditional access belong to the identity team, outside this repo.
