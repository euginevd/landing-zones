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
	count(r.errors) == 1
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
