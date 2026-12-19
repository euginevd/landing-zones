---
title: Information Security Policy
version: 3.2
owner: Chief Information Security Officer
approved-by: Executive Risk Committee
approved: 2026-07-01
source: GRC system (this is a read-only copy)
---

# Information Security Policy (read-only copy)

*Fictional policy for a fictional bank. The master copy lives in the GRC system; this copy is here so engineers and agents read the same rules. Don't edit it here: GRC raises an issue when it changes, and one pull request updates this copy, the standards and the guardrail code together.*

1. **Ownership.** Every information asset has a named owner accountable for its classification and protection.
2. **Classification.** Information is classified as public, internal, confidential or restricted. Customer information is restricted.
3. **Residency.** Restricted information is stored and processed in Australia only.
4. **Access.** Access is granted on least privilege through the corporate identity provider, reviewed every quarter, and removed when no longer needed. Privileged access is time-bound, approved and recorded.
5. **Authentication.** People use phishing-resistant multi-factor authentication. Systems use short-lived credentials; long-lived secrets are not permitted.
6. **Change.** Changes to production systems are reviewed, approved, traceable to a reason, and recorded.
7. **Encryption.** Information is encrypted at rest with keys the bank controls, and in transit with current TLS. Restricted information uses keys held in the bank's HSMs.
8. **Logging.** Security-relevant events are logged centrally, protected from alteration, and kept for seven years.
9. **Resilience.** Critical services have tested recovery within Australia, matched to their business impact.
10. **Third parties.** Material service providers are risk-assessed before use and have a tested exit plan.
11. **Vulnerabilities.** Systems are scanned and patched within the Essential Eight timeframes.
12. **Exceptions.** Exceptions are approved by the asset owner and security, recorded, and expire.
