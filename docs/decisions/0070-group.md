# 0070. One platform for the group

**Status:** Accepted, 22 December 2026

## Context

The repo told the story of one bank. The apps that land here belong to three companies with one parent, and nothing said who the group was or why they share a platform.

## Decision

The fictional customer is Reef Financial Group: a listed holding company that owns a bank, a travel insurance business and a health fund side by side, a shape APRA knows. One landing zone serves all three, because the controls they need are nearly the same. Each keeps its customer data apart, because they're separate legal companies.

Names that used the `bank` prefix (state buckets, domains, management groups, policy names, the GitHub owner) use `reef`. The company code `bank` stays, because it means one company. Pictures keep the word "bank" where they show a generic adopter.

## Alternatives

- A landing zone per company: the strongest split, but three sets of guardrails, networks and security tooling to run.
- Keep "the bank" and treat the others as its divisions: simpler, but wrong about who answers to which regulator.

## Implications

- The platform is built to the strictest rule any company faces.
- [Context](../context.md), the group's principles and its AI policy sit in the repo, so agents and engineers read them with the code.
- Tenants hold real apps only. Sample requests for clouds no app uses yet live in `tests/requests/`.
- A prefix change after a deployment would mean new buckets and a state move, so this one was made first.
