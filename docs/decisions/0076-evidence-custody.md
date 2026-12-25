# 0076. Chain of custody for incident evidence

**Status:** Accepted, 23 December 2026

## Context

The forensics stores in sec-forensics are write-once for seven years, so evidence can't be deleted. Nothing proved who collected an item, when, or that it hadn't changed since. A regulator, court or insurer asks for that record, and evidence in an APRA CPS 234 incident without it can be challenged.

## Decision

Each item gets a manifest at collection: its SHA-256 (or, for a snapshot that stays in the cloud, the checksum the cloud reports), the source account, the collector, the UTC time, the incident number and a custody log. `scripts/custody.py` signs the manifest with an HSM-backed ECDSA P-256 key in sec-forensics (KMS, Key Vault, Cloud KMS) at collection and again at every hand-off, and each entry keeps the signature before it. Only the forensics group can sign, and every read of the evidence stores goes to Sentinel, which alerts on a reader outside the group.

## Rationale

Why: signing in the cloud's key service puts every signature in the cloud's own audit log under the signer's identity, which a hash file alone can't do. ECDSA P-256 is offered as an HSM key by all three clouds, so one script verifies all of them. Verification needs only the exported public key, so legal and outside parties can check evidence without access to the clouds.

## Alternatives

- Hashes in the ticket only: no proof of who recorded them, and the ticket can be edited.
- Signing with a key the analyst holds: the cloud wouldn't log the signer, and the key could leave the group.
- An external timestamping service: a new vendor, which needs an Intent change; the cloud logs already timestamp each signature.

## Implications

- Each cloud has one more key and a few log settings to keep. AWS also has a small trail for data events on the evidence bucket, because the Control Tower trail logs management events only.
- The forensics group is `cld-security` (security engineering and SecOps) in every cloud: the AWS `lz-security` permission set, and the same group's Entra ID and Google group for the Azure and GCP keys and stores (23 Dec 2026).
- The read alert needs Sentinel UEBA to know who is in the forensics group. Without UEBA, every read alerts.
- Verifiers must get the public key from somewhere other than the manifest: the runbook keeps it in the forensics store and gives it to legal separately.
- The ServiceNow work note is pasted by hand from the script's output; it isn't automated.
