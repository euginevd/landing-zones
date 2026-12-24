package guardrails_test

import data.guardrails
import rego.v1

tags := {"app-code": "amla", "environment": "dev", "owner": "amla-owners", "company": "bank", "cost-centre": "cc-1000", "data-classification": "internal", "criticality": "standard"}

bucket(region, t) := {"resource_changes": [{"address": "aws_s3_bucket.b", "type": "aws_s3_bucket", "change": {"actions": ["create"], "after": {"region": region, "tags": t}}}]}

test_tagged_bucket_in_sydney_passes if {
	count(guardrails.deny) == 0 with input as bucket("ap-southeast-2", tags)
}

test_bucket_in_virginia_is_denied if {
	some m in guardrails.deny with input as bucket("us-east-1", tags)
	startswith(m, "GR-01")
}

test_missing_tags_are_denied if {
	some m in guardrails.deny with input as bucket("ap-southeast-2", {"app-code": "amla"})
	startswith(m, "GR-07")
}

test_app_tag_that_is_not_a_four_letter_code_is_denied if {
	t := object.union(tags, {"app-code": "aml-agents"})
	some m in guardrails.deny with input as bucket("ap-southeast-2", t)
	contains(m, "four-letter app code")
}

test_restricted_data_in_singapore_is_denied if {
	t := object.union(tags, {"data-classification": "restricted"})
	some m in guardrails.deny with input as bucket("ap-southeast-1", t)
	startswith(m, "GR-08")
}

test_confidential_data_in_singapore_is_denied if {
	t := object.union(tags, {"data-classification": "confidential"})
	some m in guardrails.deny with input as bucket("ap-southeast-1", t)
	startswith(m, "GR-08")
}

test_confidential_data_in_melbourne_is_allowed if {
	t := object.union(tags, {"data-classification": "confidential"})
	count(guardrails.deny) == 0 with input as bucket("ap-southeast-4", t)
}

test_internal_data_in_singapore_is_allowed if {
	count(guardrails.deny) == 0 with input as bucket("ap-southeast-1", tags)
}

test_deletes_are_ignored_by_create_rules if {
	inp := {"resource_changes": [{"address": "aws_iam_access_key.k", "type": "aws_iam_access_key", "change": {"actions": ["delete"], "after": null}}]}
	count(guardrails.deny) == 0 with input as inp
}

profile(name, t) := {"resource_changes": [{"address": "aws_bedrock_inference_profile.p", "type": "aws_bedrock_inference_profile", "change": {"actions": ["create"], "after": {"region": "ap-southeast-2", "name": name, "tags": null, "tags_all": t}}}]}

test_default_tags_alone_are_checked if {
	t := object.remove(tags, ["owner"])
	inp := {"resource_changes": [{"address": "aws_s3_bucket.b", "type": "aws_s3_bucket", "change": {"actions": ["create"], "after": {"region": "ap-southeast-2", "tags": null, "tags_all": t}}}]}
	some m in guardrails.deny with input as inp
	startswith(m, "GR-07")
}

test_model_profile_named_for_its_app_passes if {
	count(guardrails.deny) == 0 with input as profile("amla-dev-syd-haiku", tags)
}

test_model_profile_without_the_prefix_is_denied if {
	some m in guardrails.deny with input as profile("haiku", tags)
	startswith(m, "GR-13")
}

test_model_profile_named_for_another_app_is_denied if {
	some m in guardrails.deny with input as profile("frda-dev-syd-haiku", tags)
	startswith(m, "GR-13")
}

test_model_profile_without_tags_is_denied if {
	some m in guardrails.deny with input as profile("amla-dev-syd-haiku", {})
	startswith(m, "GR-07")
}

temporary(date) := {"resource_changes": [{"address": "aws_s3_bucket.b", "type": "aws_s3_bucket", "change": {"actions": ["no-op"], "after": {"region": "ap-southeast-2", "tags": null, "tags_all": object.union(tags, {"expiry": date})}}}]}

test_temporary_resource_past_its_date_is_denied if {
	some m in guardrails.deny with input as temporary("2027-03-31") with time.now_ns as time.parse_rfc3339_ns("2027-04-01T00:00:00Z")
	contains(m, "expired on 2027-03-31")
}

test_temporary_resource_on_its_last_day_passes if {
	count(guardrails.deny) == 0 with input as temporary("2027-03-31") with time.now_ns as time.parse_rfc3339_ns("2027-03-31T12:00:00Z")
}
