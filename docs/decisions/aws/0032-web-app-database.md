# 0032. Web app database

**Status:** Accepted, 25 December 2026

## Context

arch-desk keeps its designs, reviews and audit log in PostgreSQL. The web app blueprint had no database, so each team would have built its own.

## Risks

A database that's open, unencrypted or not backed up, holding Confidential data.

## Decision

A web app can ask for a database with `webApp: { database: postgres }`. Vending builds one Amazon RDS for PostgreSQL instance in the app's own VPC:

- Private subnets only. Only tasks in its client security group reach it, over TLS.
- Encrypted with the account's key. The admin login is made and rotated by AWS in Secrets Manager, so no password is in code.
- Prod runs in two availability zones and can't be deleted until the app is decommissioned.
- PostgreSQL logs go to CloudWatch, encrypted, for 90 days.
- Seven days of point-in-time recovery, plus the backup tier's own copies ([backup standard](../../standards/backup.md)).

The team repo gets the address, the database name, the secret and the security group as Actions variables. The app makes its own database users and never runs as the admin.

## Rationale

PostgreSQL is the portable default in the [intent](../../intent.md#portability), RDS is already an approved service, and it's what arch-desk's own design names.

## Alternatives

- Aurora PostgreSQL: scales further and fails over faster, but costs more at this size.
- Aurora DSQL: already allowed, but it has no PostgreSQL extensions, and arch-desk plans to search with one (pgvector).
- Let each team build its own: every team would have to get the same five settings right.

## Implications

- The database needs a VPC, and the request is refused without one.
- One size for everyone (`db.t4g.medium`, 20 GB growing to 200 GB) until an app shows it needs more.
- It's in the primary region only. A second region restores from the backup copy, so a critical app needs more than this before it can use it.
- Built for AWS so far.

## Review

When an app outgrows the one size, or a critical app asks for a database.
