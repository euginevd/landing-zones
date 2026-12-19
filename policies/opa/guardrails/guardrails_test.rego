package guardrails_test

import data.guardrails
import rego.v1

tags := {"app": "a", "owner": "o", "cost-centre": "cc-1000", "environment": "dev", "data-class": "internal", "criticality": "standard", "repo": "r", "commit": "c"}

bucket(region, t) := {"resource_changes": [{"address": "aws_s3_bucket.b", "type": "aws_s3_bucket", "change": {"actions": ["create"], "after": {"region": region, "tags": t}}}]}

test_tagged_bucket_in_sydney_passes if {
	count(guardrails.deny) == 0 with input as bucket("ap-southeast-2", tags)
}

test_bucket_in_virginia_is_denied if {
	some m in guardrails.deny with input as bucket("us-east-1", tags)
	startswith(m, "GR-01")
}

test_missing_tags_are_denied if {
	some m in guardrails.deny with input as bucket("ap-southeast-2", {"app": "a"})
	startswith(m, "GR-07")
}

test_restricted_data_in_singapore_is_denied if {
	t := object.union(tags, {"data-class": "restricted"})
	some m in guardrails.deny with input as bucket("ap-southeast-1", t)
	startswith(m, "GR-08")
}

test_internal_data_in_singapore_is_allowed if {
	count(guardrails.deny) == 0 with input as bucket("ap-southeast-1", tags)
}

test_deletes_are_ignored_by_create_rules if {
	inp := {"resource_changes": [{"address": "aws_iam_access_key.k", "type": "aws_iam_access_key", "change": {"actions": ["delete"], "after": null}}]}
	count(guardrails.deny) == 0 with input as inp
}
