# AWS 30-logging

One folder per region (sydney, melbourne, singapore), each its own state; only `region.tf` differs. The organisation CloudTrail and Config aggregator come from Control Tower; these folders add the regional log archive bucket (Object Lock, seven years) and Amazon Security Lake in sec-log-archive, collecting every account's logs and findings in OCSF.

Done when: an action in any account shows up in Log Archive.
