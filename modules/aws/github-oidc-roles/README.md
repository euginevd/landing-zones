# aws/github-oidc-roles

A read-only plan role and a deploy role, trusted only by one GitHub repo through OIDC. Pull requests can plan; only `main` and the `dev` and `prod` environments can deploy. Used by bootstrap and by vending for each team account.
