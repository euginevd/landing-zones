# 0019. Cost exports

**Status:** Accepted, 19 December 2026

## Context

GR-04 wants group keys everywhere, but AWS writes cost exports with S3-managed keys.

## Decision

The cost export bucket in `platform/aws/10-org` stays on S3-managed keys, as an exception to GR-04. Review it every December.

## Rationale

AWS's guide says data exports are encrypted with S3-managed keys, and that KMS has to be applied after the export is delivered. It doesn't say delivery works to a bucket that defaults to a group key, so requiring one could stop the cost data without anyone noticing. Re-encrypting each file afterwards adds a job to run and watch for little gain.

The bucket holds billing data, not customer data. It is private and versioned, and only AWS's export service can write to it through the bucket policy.

## Implications

- An exception to GR-04, reviewed every December.
- The bucket holds billing data only, is private and versioned, and only the export service writes to it.

### Sources

Read 19 December 2026: [Data protection in Data Exports](https://docs.aws.amazon.com/cur/latest/userguide/data-protection.html).
