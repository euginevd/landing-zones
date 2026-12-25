# 0080. Group policies

**Status:** Accepted, 24 December 2026

Supersedes [0028](archive/0028-standards.md).

## Context

Decision 0028 kept a read-only copy of the information security policy in docs/policies/. The group's policies, risks and rules now have a master copy in [reef-architecture](https://github.com/euginevd/reef-architecture/blob/main/policies/README.md) ([DEC-25](https://github.com/euginevd/reef-architecture/blob/main/decisions/dec-25-master-copy.md)), and a second copy here can fall out of step with it.

## Decision

This repo links to the group's policies, risks and rules, and keeps no copy of them. Cloud standards stay in docs/standards/, next to the code in policies/ that enforces them.

## Rationale

Each fact then has one home, and the standards and their code still change together.

## Alternatives

- Keep a copy here and check it against the master. It works offline, but it's one more thing to maintain.

## Implications

- docs/policies/ is gone. Every link goes to reef-architecture.
- Agents and engineers follow a link to read a policy, so they need access to that repo as well as this one.
- A policy change there doesn't reach this repo by itself. Someone raises an issue here, and one pull request updates the standard and the guardrail code.
