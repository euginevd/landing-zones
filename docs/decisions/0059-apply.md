---
status: accepted
date: 2026-12-19
owner: platform team
clouds: aws, azure, gcp
---

# 0059. Apply the approved plan

## Context

If the pipeline plans again after approval, the reviewer approves one change and another can run.

## Decision

After a merge, each root is planned with the read-only identity, and the job then waits for the reviewer in the cloud's prod environment. The apply job downloads that plan, checks its attestation and applies it without planning again. A new AWS or Azure tenant goes through twice: first the module that creates its account or subscription, then the whole folder.

Planning again after the approval means the reviewer approves one change and another can run. Terraform also refuses a saved plan once the state has moved. The two passes are needed because the workload provider signs in to an account that has to exist first.

Saved plans can hold sensitive values, so the artifact lasts one day and the workflow refuses to run in a public repo.

## Consequences

- The saved plan is the change that runs, or nothing does.
- A new AWS or Azure tenant goes through twice: account first, then the folder.
- Saved plans can hold sensitive values, so the artifact lasts one day and the workflow refuses to run in a public repo.
