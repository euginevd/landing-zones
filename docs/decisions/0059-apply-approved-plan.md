# 0059. Apply the plan that was approved

- Status: accepted
- Date: 2026-12-19
- Area: Delivery

## Decision

After a merge, each root is planned with the read-only identity, and the job then waits for the reviewer in the cloud's prod environment. The apply job downloads that plan, checks its attestation and applies it without planning again. A new AWS or Azure tenant goes through twice: first the module that creates its account or subscription, then the whole folder.

## Why

Planning again after the approval means the reviewer approves one change and another can run. Terraform also refuses a saved plan once the state has moved. The two passes are needed because the workload provider signs in to an account that has to exist first.

Saved plans can hold sensitive values, so the artifact lasts one day and the workflow refuses to run in a public repo.
