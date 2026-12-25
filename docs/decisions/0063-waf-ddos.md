# 0063. WAF and DDoS

**Status:** Accepted, 20 December 2026

## Context

Public apps in three clouds need the same web application firewall rules and DDoS protection, managed once, without a different rule set in each cloud's edge.

## Decision

Cloudflare in front of every public app in all three clouds: WAF, DDoS protection, bot management and API protection, with one rule set.

Each cloud's own edge stays behind it as the origin layer ([aws/0008](aws/0008-ingress.md), [azure/0008](azure/0008-ingress.md), [gcp/0008](gcp/0008-ingress.md)), and accepts traffic only from Cloudflare.

## Rationale

Why Cloudflare over Akamai: we considered Akamai, which is just as capable, but Cloudflare puts WAF, DDoS, bots and DNS on one platform that is simpler to run as code and costs less.

## Implications

- One WAF and DDoS rule set for every public app, changed by pull request.
- Origins refuse traffic that doesn't come through Cloudflare, so the native edges can't be reached directly.
- DNS for public names moves to Cloudflare.
