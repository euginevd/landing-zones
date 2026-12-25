# 0034. On-premises to apps

**Status:** Accepted, 25 December 2026

Builds on [aws/0020](0020-team-vpc.md) (`onPrem`) and [aws/0027](0027-inspect-inside-segments.md) (every path is inspected).

## Context

Staff open arch-desk from the office network. `onPrem: true` gave an app routes to on-premises, but the hub firewall had no rule for that traffic, so it dropped it.

## Risks

Anything on the office network can reach an app it has no business with.

## Decision

`onPrem: true` also puts the app's network on a list at the hub firewall. The firewall passes 443 from the on-premises ranges to the networks on that list, and to no others. Vending adds the entry, and decommissioning takes it off.

## Rationale

The app's owner already asks for on-premises on the request, so the rule follows a choice someone made and reviewed.

## Alternatives

- One rule for every app: less to run, but it opens apps that never asked.
- A list of staff networks per app: tighter, but the IP plan doesn't split staff from servers.

## Implications

- It opens the network and nothing more. Each app still signs people in and keeps its own security groups.
- It's one way. An app that calls an on-premises system needs a rule of its own.
- A prod app is reachable the same way as dev and test.
- Web apps have it now. `amla` and `tcla` ask for on-premises too, and get it when the `ai-agent` blueprint is next re-pinned (`HUB_LIST_TYPES` in `scripts/vend.py`).
- Palo Alto as the hub firewall needs its own rule first, as in [aws/0033](0033-approved-egress.md).
- A live firewall has to prove it: [first deploy checks](../../runbooks/first-deploy-checks.md), row 16.

## Review

If the IP plan gains a staff range, or an app needs a port other than 443.
