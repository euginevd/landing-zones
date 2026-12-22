# Break-glass

| | |
| --- | --- |
| Use when | Normal admin access is gone in a cloud: Entra ID sign-in or PIM is down, the pipeline can't act in time, and the incident lead calls break-glass. Also the quarterly test |
| Who | The incident lead decides. Two custodians open a safe together, one signs in, the other watches and keeps the paper log. SecOps confirms the alert |
| Works without | Entra ID, the PAM vault (CyberArk), SailPoint and the pipeline. Nothing in the safes depends on them ([decision 0077](../decisions/0077-break-glass-without-pam.md)) |

## Accounts and safes

| Cloud | Accounts | Sign-in | Password needed |
| --- | --- | --- | --- |
| Azure | `bg-01`, `bg-02` on the tenant's onmicrosoft.com domain, Global Administrator, in `cld-break-glass`, excluded from every conditional access policy | Passkey on a FIDO2 security key, with its PIN | No. The password is a long random value nobody keeps |
| AWS | `breakglass-1`, `breakglass-2`, IAM users in the management account; they can only assume `lz-break-glass` in member accounts, and nothing works without MFA | Password, then the FIDO2 security key | Yes |
| GCP | Two Cloud Identity super admins, not federated, alone in the break-glass OU, where only hardware security keys count as passkeys | Password, then the security key (or the key as a passkey) | Yes |

- Each account has two security keys: one in safe A and one in safe B, at two separate sites. Each safe holds a complete set, so either site alone is enough.
- The safes are fireproof and have dual-combination locks. The two halves of each combination are held by different people, so nobody opens a safe alone. Custodians are named in the safe register kept with the security team, not in this repo: at least two from SecOps leads and two from platform SRE leads per safe.
- Passwords and key PINs are written at the sealing ceremony and split in two. Each half goes in its own numbered, tamper-evident envelope, written and sealed by a different custodian. The safe holds both envelopes; opening it already takes two people.
- No break-glass password, PIN or key lives in CyberArk, a password manager, email or a ticket.

## Prerequisites

- An incident is open, or the quarterly test is booked and SecOps has been told.
- A designated admin workstation that doesn't depend on Entra sign-in (a privileged access workstation with a local account), on a network path outside the hub.
- The paper log: a bound, page-numbered book kept in each safe, and a pen.

## Steps

1. Two custodians open the nearer safe. In the paper log, write the date, the time, both names, the incident or test reference and the envelope and seal numbers before breaking any seal.
2. Take out only the key and envelopes for the account you need. Leave the rest sealed.
3. Sign in, in this order, and only as far as the incident needs:

   | Cloud | Steps |
   | --- | --- |
   | Azure | Open the Entra admin centre or Azure portal in a private window. Choose **Sign-in options**, then **Face, fingerprint, PIN or security key**. Insert the key, enter its PIN, touch it. You're Global Administrator; elevate to User Access Administrator only if Azure resources need it, and remove it afterwards |
   | AWS | Sign in to the management account's console as the IAM user with the password, then the security key. Switch role to `lz-break-glass` in the member account you need (MFA is already present in the session) |
   | GCP | Sign in at admin.google.com or the Cloud console with the account name, password and security key. Work as super admin only for what the incident needs |

4. The second custodian logs every action on paper as it happens: time, cloud, account, what was changed and why. Systems may be down, so the paper log is the record until it can be copied into the incident.
5. Sign out as soon as normal access is back. Don't leave a break-glass session open.
6. Put the key back in the safe. Put the opened envelopes in a sealed evidence bag, numbered in the log. Both custodians sign the log and close the safe.

## Rotate and re-seal

Within one business day of any use or test:

1. Azure: reset the password to a new long random value nobody keeps. If a key left the safe's site, or its PIN was seen by anyone but the custodians, delete that passkey from the account and register a new key (see below).
2. AWS and GCP: set a new password. Write it, split it in two halves on two new numbered envelopes, each written and sealed by a different custodian.
3. If a safe combination was used by someone who has since left or changed role, change that combination.
4. Copy the paper log into the incident or test record, including seal numbers, and file the evidence bag with SecOps.
5. Post-incident review: was the use authorised, and did every action match the log?

## Registering keys (by hand)

Terraform sets the policies; it can't register a key in any cloud.

| Cloud | How |
| --- | --- |
| Azure | An Authentication Policy Administrator issues a one-time Temporary Access Pass to the account. The custodian signs in with it at the Security info page and adds a passkey on each of the two security keys, setting a PIN. The `cld-break-glass` passkey profile accepts only attested, device-bound keys |
| AWS | An IAM admin opens the user in the IAM console, **Assign MFA device**, **Passkey or Security Key**, once per key (AWS allows this only in the console, not through the API) |
| GCP | The custodian signs in as the account, enrols 2-Step Verification with both security keys, and turns on **Skip passwords when possible** if wanted |

GCP settings for the break-glass OU, in the Admin console (the Policy API can't set them): 2-Step Verification enforced with **Only security key** as the allowed method, and super admin account recovery off.

## Quarterly test

Every quarter, and after a custodian leaves or a key is replaced, for each of the six accounts:

1. Tell SecOps the test is running and which accounts.
2. Open the safe with two custodians and sign in as in the steps above, with Entra sign-in and CyberArk not used at any point.
3. Check the alert: the Sentinel incident **Break-glass account sign-in** for Azure; the break-glass alarm email and the sign-in event in Sentinel for AWS and GCP. Note the time it arrived.
4. Check the account can do one admin read (list role assignments, organisation accounts or org policies).
5. Rotate and re-seal as above.
6. Record the result below in a pull request.

| Date | Accounts tested | Alert seen (time) | Rotated and re-sealed | By |
| --- | --- | --- | --- | --- |
| not yet run | | | | |

## Verify

Each account signed in with only what was in the safe, its alert arrived, and the log, envelopes and seal numbers match.

## Rollback

Not applicable. Changes made under break-glass are reconciled through a pull request afterwards, as for any emergency change.
