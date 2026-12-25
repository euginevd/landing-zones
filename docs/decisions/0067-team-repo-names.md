# 0067. Team repo names

**Status:** Accepted, 19 December 2026

Partly supersedes [0060](0060-appcode.md) (the team repo is named after the app code).

## Context

Vending created a repo named after the app code and made the deploy role trust only that. Both live apps already had repos with other names: amla lives in `aml-agents` and tcla in `travel-claims`. The role would have trusted repos that don't hold the app, so neither pipeline could deploy.

## Decision

A request can name the team's existing repo in `spec.repo`. When it does:

- The deploy and plan roles trust that repo and nothing else, one GitHub environment per account, as before.
- Vending adds the environments and their variables. It doesn't create the repo, change its settings or write starter files, because taking over a live repo would overwrite its files and make a public one private.
- No two requests can name the same repo, and none can name `landing-zones`. A shared repo could deploy into another app's account.

Leave the field out and vending makes a repo named after the app code, as it does today. Everything else (accounts, roles, tags, the GitHub team) still uses the app code.

It's built for AWS. Azure and Google Cloud refuse the field until their blueprints take a repo name.

## Alternatives

- Rename both repos to their app codes: no code to write, but it breaks public links, and the readable name is the better one.
- Import the existing repos into vending: the platform would keep its branch rules, but the first apply would overwrite the README and workflows.

## Implications

- The tenant folders of amla and tcla change with no new blueprint version.
- An existing repo keeps its own branch rules, so the platform no longer guarantees a review on its main branch. Deploys still come only from main, and prod still waits for a reviewer. The team turns on required reviews before its first deploy.
- The account's `repo` tag still holds the app code, because the account blueprint sets it. Cost reports use `app-code`, so nothing depends on it.
- Rollback: take `spec.repo` out and generate again.
