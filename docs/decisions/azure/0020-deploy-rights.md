# 0020. Least-privilege deploy identity

**Status:** Accepted, 19 December 2026

## Context

`id-lz-deploy` held Owner on the tenant root group, so a stolen workflow token behind `azure-prod` could grant anyone anything in every subscription (#220). Two things still needed Owner: the built-in "Configure Microsoft Defender CSPM plan" policy in ALZ's `Deploy-MDFC-Config`, whose remediation identity gets Owner, and the Owner grant for `cld-platform-admin` in 20-identity.

## Decision

The deploy identity gets Contributor, Resource Policy Contributor, a custom `lz-role-definition-writer` role for ALZ's custom roles, and Role Based Access Control Administrator with a condition. The condition lets it write or delete role assignments only for an allow-list of roles (`deploy_grantable_roles` in 00-bootstrap: what layers 10 to 60, vending and the ALZ policy identities hand out) and only to service principals and groups. Owner and User Access Administrator are never on the list; a test fails if they appear.

Defender CSPM leaves the policy. The group library swaps the root archetype for `root_reef`, which assigns `Deploy-MDFC-Reef`: the same policy set without its CSPM member. CSPM is set in code instead, as a `CloudPosture` pricing on every platform subscription (40-security) and every vended subscription (subscription vending).

`cld-platform-admin`'s Owner grant moves to 00-bootstrap, which a person applies by hand.

## Alternatives

- Keep Owner but restrict it to known principal IDs: the policy identities are created by the same apply, so their IDs aren't known in time.
- Keep the CSPM policy and grant its identity Owner by hand: every library bump would need a person to re-check it.

## Implications

- No pipeline identity can grant Owner or User Access Administrator, or give a person a role directly.
- Subscriptions that aren't vended or platform, such as brownfield ones in the transitional group, no longer get CSPM from policy. Set it by hand or through 60-transitional until they're vended.
- Vended subscriptions keep RBAC Administrator on their own deploy identity, with its own condition. Because a role assignment condition can't require that the new assignment has a condition, `id-lz-deploy` could still grant an unconditioned RBAC Administrator to a service principal. Splitting a vending identity from the platform one closes that gap; it's the next step if wanted.
- A new role in any layer needs adding to the allow-list in the same pull request, or the apply fails.
