# 0028. Company perimeter

**Status:** Accepted, 19 December 2026

## Context

The data perimeter (GR-12) trusts any identity in the organisation. With several companies in one organisation, a role in one could read another's Restricted data if a bucket policy or key policy let it.

## Decision

One resource control policy per company, attached to that company's Restricted accounts. It denies S3, KMS, Secrets Manager, SQS, SNS, DynamoDB, Aurora DSQL, AgentCore and role assumption to every principal except the company's own accounts, the platform accounts and AWS services.

`40-security` builds the account lists from the approved requests and the accounts that exist. It names who is trusted, not who is refused, so an account nobody has listed is kept out.

Like every new RCP it's tried on Policy Staging first, so it attaches when `enforce_company_perimeter` is set.

## Alternatives

- Refuse the other companies' accounts by name: a new account would have access until someone listed it.
- An OU per company and `aws:PrincipalOrgPaths`: no account lists, but it would double up the OU tree, which is split by environment.

Source: [services that support RCPs](https://docs.aws.amazon.com/organizations/latest/userguide/orgs_manage_policies_rcps.html).

## Implications

- A role from another company is refused even when the resource's own policy allows it.
- After vending an account, apply `40-security` again. Until then the new account can't reach its own company's Restricted data in other accounts.
- A policy holds about 300 account IDs before it meets the 5,120-character limit.
- Sharing between companies goes through an approved interface, such as an API, not direct access to the data.
- RCPs don't cover every service. RDS databases, for one, still rely on their own sign-in and the network. They don't apply to service-linked roles or AWS managed keys either.
