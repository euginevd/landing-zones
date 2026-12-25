# 0026. Teams make their own model profiles

**Status:** Accepted, 19 December 2026

Partly supersedes [aws/0016](../aws/0016-ai-previews.md) (one application inference profile per app, made by vending).

## Context

Vending made one application inference profile per app and region, copied from Sonnet. Apps now use two or three models, and one profile can't show what each costs. Making more in the blueprint would mean a landing zone change every time a team picks a model.

## Decision

The team repo makes its own profiles, one per approved model, each copied from the model's `au.` profile. The ai-agent blueprint no longer makes one.

- **Tags, in the cloud.** The deploy role is refused `CreateInferenceProfile` unless the request carries the account's own `app-code`, `environment` and `cost-centre`. It can't change those tags to another value, or take them off, afterwards. `lz-scp-pipeline-only` already stops any other role in the account making one.
- **Name, on the plan.** The name starts with `<app>-<env>-`. IAM has no condition key for a profile's name, and its ARN holds a random ID, so an OPA rule under GR-13 checks the name on every plan.
- **Model, in the SCP.** GR-13 still decides which models a profile can copy and call ([aws/0025](../aws/0025-exact-model-versions.md)).

## Alternatives

- A list of models as a blueprint input: the platform team would be in the way of every model choice, for no extra control.
- A shared module for profiles: more to version, and the deploy role's rules hold with or without it.

## Implications

- Spend splits by app, environment, cost centre and model.
- A wrong name can only get past if the plan check is skipped. The cost tags would still be right, so spend still reaches its owner.
- Tenants pin the blueprint, so nothing changes for them until they're re-pinned. Re-pinning deletes the vended profile, so every app on the blueprint makes its own profiles first.
- Rollback: put the tenant's old pin back and apply. The vended profile comes back with a new ARN.
