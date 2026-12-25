# 0082. Post-quantum evidence signing

**Status:** Accepted, 24 December 2026

Adds to [0076](0076-evidence-custody.md) and [0057](0057-post-quantum.md).

## Context

Incident evidence is signed with ECDSA P-256, which the Australian Signals Directorate (ASD) says to stop using by the end of 2030. The crypto transition plan leaves it out. Evidence is kept for seven years, so something signed in 2028 still has to hold up in 2035, after the old method is retired.

## Decision

| By | What changes |
| --- | --- |
| End of 2028 | Every new record gets two signatures, the old one and a new one |
| End of 2030 | Every record still being kept has a new signature as well. The old key stops signing |

- **Method:** ML-DSA-87. ASD's manual won't approve the smaller ML-DSA-65 after 2030.
- **Key:** one key in AWS KMS signs evidence from all three clouds, until the other two can do it in hardware. On 24 December 2026 Google's page offered it in software only, and Azure's key page didn't list it. Only the record's fingerprint goes to AWS, never the evidence.
- **Old signatures stay.** The new one goes on top, so the history still reads from the start.
- **Checking still needs no cloud:** `scripts/custody.py` checks both signatures, against public keys kept apart from the record.
- **Who signs:** still only the forensics group.

This is the plan only. The key and the code come later.

## Implications

- When it's built, a test should show that a record with a broken new signature is refused, and that one signed only the old way fails after 2030.
- Until then `scripts/custody.py` makes and checks one signature, as 0076 says.
- Evidence from Azure and Google Cloud will depend on AWS KMS for its second signature.

### Sources

Read on 24 December 2026: ASD's [plan for post-quantum cryptography](https://www.cyber.gov.au/publication/planning-for-post-quantum-cryptography) and its [December 2026 manual](https://www.cyber.gov.au/ism/2026-12/guidelines-for-cryptography), and the key pages from [AWS](https://docs.aws.amazon.com/kms/latest/cryptographic-details/crypto-primitives.html), [Google](https://docs.cloud.google.com/kms/docs/algorithms) and [Azure](https://learn.microsoft.com/en-us/azure/key-vault/keys/about-keys).
