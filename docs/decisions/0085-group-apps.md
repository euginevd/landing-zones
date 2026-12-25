# 0085. Group apps

**Status:** Accepted, 25 December 2026

Partly supersedes [0068](0068-company.md) (`group` can't be requested).

## Context

arch-desk checks solution designs for every company in the group, and the group's enterprise architect owns it. A request could name only `bank`, `travel` or `health`, so it would have had to carry the wrong owner.

## Risks

An app that belongs to nobody in particular: its spend, its data and its approvals land on a company that didn't ask for it.

## Decision

`group` is a value a request can use for `spec.company`. It means Reef Financial Group itself: an app every company uses, or one owned by a group function.

- It's one more entry in the list in the request schema, so the platform layers pick it up from there. The AWS tag policy no longer adds it by hand.
- It gets its own key area in Azure and Google Cloud like any company ([0069](0069-company-keys.md)). On AWS, a group app with Restricted data gets its own external key store path when it needs one.
- An app that one company owns and others also use stays with that company.

## Rationale

The platform already tags its own resources `group`, and it means the same owner. A second word for the same thing would split the group's spend in two.

## Alternatives

- A new code for group apps, such as `corp`: tells apps from the platform at a glance, but the app code already does that (`plat` is the platform).
- Give each group app to the company that uses it most: wrong about who pays and who approves.

## Implications

- Spend for `company: group` covers the platform and group apps together. The app code splits them.
- The company perimeter ([aws/0028](aws/0028-company-perimeter.md)) gives group apps with Restricted data their own policy. arch-desk is Confidential, so it has none.
- The key custodians have one more ceremony to run before the first group app with Restricted data.

## Review

If group apps grow enough that their spend needs a line of its own.
