# 0072. ASD Essentials in place of the Essential Eight

**Status:** Accepted, 22 December 2026

## Context

The Australian Signals Directorate (ASD) released [ASD Essentials](https://www.cyber.gov.au/news/asd-essentials-evolving-our-approach-to-cyber-security-resilience) in 2026 as the next step on from the Essential Eight. ASD keeps both going during the transition. This repo mapped its guardrails to the Essential Eight and set maturity level three as a target.

## Decision

Map each guardrail to [ASD Essentials for enterprise IT](https://www.cyber.gov.au/sites/default/files/2026-10/ASD%20Essentials%20for%20enterprise%20IT.pdf), by the principle its action sits under, such as PRO-10 for backups. Drop the maturity target, because the new guidance has no maturity levels.

## Alternatives

- Keep both columns: more to maintain, for a framework that's being replaced.
- ASD's Essentials for cloud: it's for organisations that run on SaaS and PaaS alone, and this platform runs servers and networks too.

## Implications

- Ten guardrails map to it, where two mapped to the Essential Eight. Logging, segmentation, credentials and supplier assurance now have a match.
- ASD leaves patch timeframes to each organisation, so the group sets its own by risk. The patch policy stays as it was: a daily scan, a weekly install and critical fixes within 48 hours.
- Earlier records that name the Essential Eight stay as they were written.
