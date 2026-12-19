# aws/break-glass

Two emergency IAM users in the management account, independent of Entra, and a `lz-break-glass` role in every member account (deployed by a service-managed StackSet) that only those users can assume, with MFA. Every sign-in and every assume raises an alarm. Passwords are set by hand and vaulted in BeyondTrust; no access keys exist.
