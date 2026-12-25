# 0083. Confidential data residency

**Status:** Accepted, 24 December 2026

Extends GR-08, and adds to [0004](0004-regions.md) and [0081](0081-overseas-access.md).

## Context

The group's rule, [STD-001](https://github.com/euginevd/reef-architecture/blob/main/standards/std-001-residency.md), keeps Confidential and Restricted data in Sydney and Melbourne. The placement policy refused both in Singapore, but GR-08 only covered Restricted. So Confidential data had one layer fewer.

## Decision

GR-08 covers both classes: in the pipeline, in the policy each AWS account gets at vending, and in Azure. Google Cloud's rule already covers everything in Production. It goes straight to deny, without an audit stage, because nothing is deployed yet.

## Alternatives

- Leave it to the placement policy. It checks the request, and not what's built later.

## Implications

- A Confidential workload can't be built in Singapore. Public and Internal ones still can.
- The platform's own Singapore log archive was tagged `confidential`, so this rule would have refused it. [0084](0084-singapore-logs.md) takes it out and sends Singapore's logs to Sydney.
