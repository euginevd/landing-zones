# 0029. What app teams get from the platform

**Status:** Accepted, 19 December 2026

## Context

`tcla` is the first app to use Aurora DSQL, Textract, Cognito and its own API Gateway API on the `ai-agent` blueprint (#273). Some of what it needs was missing for it alone, and some for every tenant.

## Decision

Add it to the platform once, for every tenant, unless the app can do without.

- **Services.** GR-11 allows `cognito-idp`, `dsql`, `textract` and `s3vectors`. The `ai-agent` boundary allows `dsql:*` and `textract:*`, and `cognito-idp:AdminSetUserPassword` in dev and test only, for test sign-in.
- **Workload key.** The account's KMS key names CloudWatch Logs and Aurora DSQL in its policy, limited to this account's log groups and clusters. Everyone else still gets access through IAM.
- **Endpoints.** The hub shares `cognito-idp` and `textract`. AWS doesn't serve a user pool that has a domain through this endpoint, so an app that checks tokens from such a pool gets its public keys at deploy, not at run time.
- **API Gateway.** The hub's `execute-api` zone answers for every API Gateway name, so an app in the network calls a private API. The team repo gets the endpoint's ID as `EXECUTE_API_ID` and allows only that endpoint in the API's resource policy. An API for the public stays regional and separate.
- **API access logs.** The account baseline sets API Gateway's logging role in each region.
- **State lock.** The plan role can read the team's state and write its lock, and nothing else.

Two things stay as they are:

- **WAF.** Firewall Manager puts the web ACL on every CloudFront distribution in the organisation, so there's no ID to publish and no tag to add.
- **Plans against dev.** A pull request can't use a tenant's `dev` environment. Its deploy role trusts that environment, so unmerged code would be able to deploy. Pull requests plan with the read-only plan role.

## Alternatives

- Let a tenant ask for each service in its request: more fields and a longer review, when the assessment is per service, not per team.
- Drop the `execute-api` zone so public names resolve: the VPC has no route to the internet, so the call would still fail.

## Implications

- Four more services to keep in the CPS 230 assessment.
- Two more shared endpoints in each region, paid for once by the network account.
- `EXECUTE_API_ID` reaches a team only if its request asks for a network.
- Rollback: put the tenant's old pin back. Log groups and clusters encrypted with the key need the new key policy, so move them off it first.
