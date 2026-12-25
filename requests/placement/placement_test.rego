package placement_test

import data.placement
import rego.v1

aml := {
	"kind": "Create",
	"spec": {
		"workloadType": "ai-agent",
		"dataClass": "restricted",
		"customerData": true,
		"criticality": "critical",
		"regions": {"primary": "sydney", "recovery": "melbourne"},
		"aiServices": ["bedrock-agentcore", "claude"],
		"techStack": ["python", "containers"],
		"dependsOn": [{"system": "transaction-monitoring", "cloud": "onprem", "volume": "high"}],
		"materialProvider": true,
	},
}

test_aml_agents_lands_on_aws if {
	r := placement.recommendation with input as aml
	r.cloud == "aws"
	r.region == "sydney"
	count(r.errors) == 0
	"azure" in object.keys(r.ruledOut)
	count(r.gates) == 2
}

test_customer_data_not_in_singapore if {
	req := json.patch(aml, [{"op": "replace", "path": "/spec/regions/primary", "value": "singapore"}])
	r := placement.recommendation with input as req
	"Rule 1: customer data can't be placed in singapore" in r.errors
}

test_microsoft_stack_goes_to_azure if {
	req := json.patch(aml, [
		{"op": "replace", "path": "/spec/aiServices", "value": ["azure-openai"]},
		{"op": "replace", "path": "/spec/techStack", "value": ["dotnet"]},
		{"op": "replace", "path": "/spec/dependsOn", "value": []},
	])
	placement.recommendation.cloud == "azure" with input as req
}

test_data_platform_goes_to_gcp if {
	req := json.patch(aml, [
		{"op": "replace", "path": "/spec/workloadType", "value": "data-platform"},
		{"op": "replace", "path": "/spec/aiServices", "value": []},
		{"op": "replace", "path": "/spec/dependsOn", "value": []},
	])
	placement.recommendation.cloud == "gcp" with input as req
}

test_heavy_dependency_wins if {
	req := json.patch(aml, [
		{"op": "replace", "path": "/spec/aiServices", "value": ["claude"]},
		{"op": "replace", "path": "/spec/dependsOn", "value": [{"system": "core-banking-api", "cloud": "gcp", "volume": "high"}]},
	])
	placement.recommendation.cloud == "gcp" with input as req
}

test_concentration_limit if {
	req := json.patch(aml, [{"op": "replace", "path": "/spec/aiServices", "value": ["claude"]}])
	r := placement.recommendation with input as req with data.placement_config.critical_workloads.aws as 10
	r.cloud != "aws"
	"aws" in r.overLimit
}

test_restricted_data_not_recovered_offshore if {
	req := json.patch(aml, [
		{"op": "replace", "path": "/spec/customerData", "value": false},
		{"op": "replace", "path": "/spec/regions/recovery", "value": "singapore"},
	])
	r := placement.recommendation with input as req
	count(r.errors) == 1
}

test_recovery_must_differ_from_primary if {
	req := json.patch(aml, [{"op": "replace", "path": "/spec/regions/recovery", "value": "sydney"}])
	r := placement.recommendation with input as req
	"Rule 3: the recovery region must differ from the primary" in r.errors
}

test_critical_needs_a_recovery_region if {
	req := json.patch(aml, [{"op": "remove", "path": "/spec/regions/recovery"}])
	r := placement.recommendation with input as req
	"Rule 3: critical workloads need a recovery region" in r.errors
}

with_vpc := json.patch(aml, [
	{"op": "add", "path": "/spec/environments", "value": ["dev", "test", "prod"]},
	{"op": "add", "path": "/spec/network", "value": {"vpc": true, "internet": "none", "onPrem": true}},
])

test_vpc_on_aws_is_allowed if {
	r := placement.recommendation with input as with_vpc
	r.cloud == "aws"
	count(r.errors) == 0
}

test_vpc_only_on_aws_for_now if {
	req := json.patch(with_vpc, [
		{"op": "replace", "path": "/spec/aiServices", "value": ["azure-openai"]},
		{"op": "replace", "path": "/spec/techStack", "value": ["dotnet"]},
		{"op": "replace", "path": "/spec/dependsOn", "value": []},
	])
	r := placement.recommendation with input as req
	r.cloud == "azure"
	"Network: a VPC can only be vended on AWS so far" in r.errors
}

test_vpc_checks_the_approved_cloud if {
	req := json.patch(with_vpc, [{"op": "add", "path": "/placement", "value": {"cloud": "gcp"}}])
	"Network: a VPC can only be vended on AWS so far" in placement.recommendation.errors with input as req
}

test_no_vpc_in_sandbox if {
	req := json.patch(with_vpc, [{"op": "replace", "path": "/spec/environments", "value": ["sbx", "dev"]}])
	r := placement.recommendation with input as req
	count(r.errors) == 1
}

test_network_off_changes_nothing if {
	req := json.patch(with_vpc, [
		{"op": "replace", "path": "/spec/network", "value": {"vpc": false}},
		{"op": "replace", "path": "/spec/environments", "value": ["sbx"]},
	])
	r := placement.recommendation with input as req
	count(r.errors) == 0
}

test_approved_route_needs_sign_off if {
	req := json.patch(with_vpc, [{"op": "replace", "path": "/spec/network", "value": {"vpc": true, "internet": "approved", "destinations": ["microsoft-sign-in", "github"]}}])
	"Network: a route out to github, microsoft-sign-in needs the network team and security engineering to approve it" in placement.recommendation.gates with input as req
}
