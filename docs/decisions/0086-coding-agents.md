# 0086. Coding agents

**Status:** Accepted, 31 December 2026

Supersedes [0052](archive/0052-coding-agents.md).

## Context

0052 ran all Claude Code through Amazon Bedrock. That path has no Claude admin console, usage dashboard or Compliance API, and no way to claim the personal Claude accounts staff already have. The bank's payments code can't go to a model outside Australia.

## Risks

Code and prompts are processed outside Australia, or staff keep using personal accounts that nobody can see.

## Decision

GitHub Copilot stays the baseline. Claude Code, for agentic work, runs two ways:

- **Claude Enterprise** for most teams, with sign-in through Entra ID.
- **Amazon Bedrock in Sydney and Melbourne** for payments, and for any repo that holds Confidential or Restricted data.

Both have central settings and logging.

## Rationale

Claude Enterprise lets the group manage accounts, settings and usage in one place. Bedrock keeps the data that has to stay in Australia under [STD-001](https://github.com/euginevd/reef-architecture/blob/main/standards/std-001-residency.md) in Sydney and Melbourne.

## Alternatives

- Bedrock for everyone, as in 0052: all code stays in Australia, without the admin console or a way to claim personal accounts.
- Claude Enterprise for everyone: simpler, but payments code would leave Australia.

## Implications

- Code and prompts from teams on Claude Enterprise are processed outside Australia. That needs a supplier assessment and an accepted risk before anyone starts.
- The group's [data classes](https://github.com/euginevd/reef-architecture/blob/main/docs/data.md#1-classes) keep Internal data in Sydney, Melbourne or Singapore, so Internal code on Claude Enterprise needs an exception too.
- This picks the design and approves nothing for use. [GEX-12](https://github.com/euginevd/reef-architecture/blob/main/risk/exceptions/gex-12.md) is still a draft.
- Two paths mean two sets of settings to keep the same.

## Review

If Claude Enterprise can process data in Australia, or the risk or the exception is refused.
