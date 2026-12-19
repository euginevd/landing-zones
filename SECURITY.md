# Security policy

This is a public reference repo with fictional data. It holds no credentials, state or real account IDs, and nothing in it is deployed.

## Reporting a vulnerability

Please report security problems privately through GitHub's private vulnerability reporting: the **Security** tab, then **Report a vulnerability**. Don't open a public issue.

You'll get an acknowledgement within five working days. If the report is confirmed, the fix goes in through a normal pull request and the advisory is published once it's merged.

## In scope

- A guardrail, policy or module that doesn't do what its docs say, for example an SCP that lets a person write outside Sandbox.
- A secret, credential or real identifier committed to the repo.
- A workflow that could leak a token or run untrusted code once switched on.
