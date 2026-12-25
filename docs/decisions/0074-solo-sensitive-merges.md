# 0074. Agent merges of Sensitive changes while the repo has one maintainer

**Status:** Accepted, 22 December 2026

## Context

AGENTS.md rule 9 lets an agent merge Docs and Standard pull requests once required checks pass, and keeps Sensitive and Intent ones for a person. This public repo has one maintainer, who reviews every change in the session where an agent builds it, so a Sensitive change waits on a click from the same person who already approved it.

## Decision

While the repo has a single maintainer, the owner may tell an agent, in the session, to merge a named Sensitive pull request once its required checks pass. The instruction names the pull request or issue; a general "merge everything" doesn't count. Intent pull requests still wait for the owner. The pull request says that the owner allowed the merge, and when.

## Alternatives

- Keep rule 9 and have the owner click merge on each Sensitive pull request. Kept for any bank that copies this repo.

## Implications

- Sensitive changes land without the extra click, and the record of who allowed each one stays in the pull request.
- This removes the second person from Sensitive changes. A bank doesn't take this: it keeps rule 9 as it was, with two reviewers, one from security (rule 4).
- It ends when a second maintainer joins.
