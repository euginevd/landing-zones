# 0081. Overseas access

> Dated 24 December 2026. Supersedes [0016](0016-offshore.md).

## Context

Part of the engineering team works from Bengaluru. Decision 0016 kept them away from production customer data, but the data classification standard still let Confidential data be read from overseas. The group's rule, [STD-001](https://github.com/euginevd/reef-architecture/blob/main/standards/std-001-customer-data-stays-in-australia.md), keeps Confidential data in Sydney and Melbourne as well as Restricted.

## Decision

Staff overseas can't read Confidential data. Engineers in Bengaluru work on all code, and get no role in `prod` accounts tagged `restricted` or `confidential`.

The shared platform's own designs are Internal, so those engineers can keep working on the platform. Every other system design stays Confidential.

## Consequences

- The platform's central logging accounts on AWS and Azure are tagged `confidential`, so engineers in Bengaluru can't read the log archives. Someone in Australia does that work. The rest of the platform's layers are tagged `internal` and stay open to them.
- The limit is applied through group membership in SailPoint, as before. No guardrail in this repo checks where a person is.

## Alternatives

- Read-only access to Confidential data from overseas, as the standard had it. It goes against STD-001.
