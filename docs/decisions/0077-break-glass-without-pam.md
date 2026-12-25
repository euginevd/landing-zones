# 0077. Break-glass without PAM

**Status:** Accepted, 23 December 2026

Partly supersedes [0061](0061-pam.md): break-glass credentials leave CyberArk.

## Context

Break-glass passwords were vaulted in CyberArk and the hardware keys sat in a safe. If CyberArk is down at the same time as Entra ID (a network outage, ransomware, a bad change), nobody can get a password, so break-glass fails in the case it exists for (#221). Microsoft recommends passkeys (FIDO2) for emergency access accounts, stored in fireproof safes in separate locations, and a test at least every 90 days.

## Decision

Everything needed to use a break-glass account sits in two dual-control safes at two sites, and nowhere else:

- **Azure:** the two accounts sign in with passkeys on FIDO2 security keys, with no password. The landing zone manages the tenant's passkey (FIDO2) method policy in `platform/azure/20-identity`: enabled, the default profile for all users, and a break-glass profile (device-bound, attestation enforced at registration) for the role-assignable `cld-break-glass` group. Nobody is excluded. The accounts stay out of every conditional access policy.
- **AWS:** the IAM users still need a password, so it's sealed, split in two envelopes, in each safe with two FIDO2 keys per user. A policy denies them everything without MFA and stops them changing their own MFA devices.
- **GCP:** the super admins sit in their own OU, where a Cloud Identity policy accepts only hardware security keys as passkeys. 2-Step Verification enforcement and the security-key-only method are set in the Admin console, because the Policy API can't write them. Passwords are sealed and split as on AWS.
- Each account has two keys, one per safe. Opening a safe takes two people. Use and the quarterly test follow [the break-glass runbook](../runbooks/break-glass.md).

## Rationale

A vault the outage can take down can't be the only way in, and a second copy in CyberArk would be one more place to rotate and one more path to the most privileged accounts.

## Alternatives

- Keep passwords in CyberArk with a printed copy in the safe: two stores to keep in step, and the safe copy was the real fallback anyway.
- Certificate-based authentication for the Azure accounts: Microsoft's other option, but it depends on a PKI the group would have to keep up during the same outage.

## Implications

- Break-glass works with Entra, CyberArk, SailPoint and the pipeline all down.
- The landing zone, not the identity team, now owns the Entra passkey method policy. A change to passkeys for everyone goes through this repo.
- Registering keys, the safes and their custodians, and the quarterly test are people's work, recorded in the runbook. CyberArk no longer audits break-glass checkout; the paper log, seal numbers and the sign-in alerts do.
- Safes cost money and floor space at two sites, and custodians must be kept current as people leave.
