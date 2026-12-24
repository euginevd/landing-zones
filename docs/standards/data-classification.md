# Data classification standard

Four classes. Customer data is always `restricted`.

| Class | Examples | Regions | Offshore access | Keys |
| --- | --- | --- | --- | --- |
| `public` | Marketing pages, published rates | Any approved | Yes | Cloud-managed allowed |
| `internal` | Internal docs, non-customer telemetry, the shared platform's own designs | Any approved | Yes | Customer-managed |
| `confidential` | Staff data, contracts, unreleased results | Sydney and Melbourne only | No | Customer-managed |
| `restricted` | Customer data, transaction data, SMRs | Sydney and Melbourne only | No | Group-held (external key store) |

The class on each request drives:

- Region: `confidential` and `restricted` can't be placed or recovered in Singapore. The placement policy refuses both, and so does GR-08 in the cloud itself ([decision 0083](../decisions/0083-confidential-residency.md)).
- Placement: the first hard rule in requests/placement/.
- Offshore access: engineers in Bengaluru get no role in `prod` accounts tagged `restricted` or `confidential` ([decision 0081](../decisions/0081-overseas-access.md)).
- Keys: see keys-and-secrets.md.

## Enforcement

The request schema, the placement policy, GR-08 in each cloud and the `data-classification` tag.

## Exceptions

Exceptions go in the [exceptions register](../../policies/exceptions/README.md): one control, one scope, an owner, platform and security approval, and an expiry within 12 months.
