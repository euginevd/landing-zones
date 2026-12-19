# AWS 30-logging

Central logs for every account. Spec: docs/spec/aws.md section 4.

## What it builds

| Piece | What it does |
| --- | --- |
| Organisation CloudTrail, Config aggregator | Come from Control Tower, not this layer |
| Log archive bucket | In sec-log-archive, per region, Object Lock for seven years |
| Amazon Security Lake | Collects every account's logs and findings in OCSF |

## State and regions

One folder per region (`sydney`, `melbourne`, `singapore`), each its own state. Only `region.tf` differs.

## By hand

None.

## Done when

An action in any account shows up in Log Archive. Tested by `sydney/tests/logging.tftest.hcl`.
