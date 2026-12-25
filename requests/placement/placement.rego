# Cloud workload placement standard (docs/standards/placement.md), rules in order.
package placement

import rego.v1

cfg := data.placement_config

spec := input.spec

primary := spec.regions.primary

recovery := object.get(spec.regions, "recovery", null)

needs := {s | some s in object.get(spec, "aiServices", [])}

# 1. Customer data stays in Australia.
errors contains msg if {
	spec.customerData
	not primary in cfg.australian_regions
	msg := sprintf("Rule 1: customer data can't be placed in %s", [primary])
}

errors contains msg if {
	spec.customerData
	recovery != null
	not recovery in cfg.australian_regions
	msg := sprintf("Rule 1: customer data can't be recovered to %s", [recovery])
}

# Confidential and restricted data stay in Australia too, including their recovery copy (resilience.md).
errors contains msg if {
	spec.dataClass in {"confidential", "restricted"}
	some r in {primary, recovery}
	r != null
	not r in cfg.australian_regions
	msg := sprintf("Rule 1: %s data can't be placed or recovered in %s", [spec.dataClass, r])
}

# A recovery region must be a different region, and critical workloads must name one.
errors contains "Rule 3: the recovery region must differ from the primary" if {
	recovery == primary
}

errors contains "Rule 3: critical workloads need a recovery region" if {
	spec.criticality == "critical"
	recovery == null
}

# Network vending is built for AWS so far, and Sandbox has no segment to attach to.
wants_vpc if spec.network.vpc

errors contains "Network: a VPC can only be vended on AWS so far" if {
	wants_vpc
	object.get(object.get(input, "placement", {}), "cloud", recommended) != "aws"
}

errors contains "Network: Sandbox isn't attached to the network hub, so it can't have a VPC; request it for dev, test or prod" if {
	wants_vpc
	"sbx" in spec.environments
}

# 2. Services asked for must exist in the primary region.
ruled_out[cloud] := sprintf("Rule 2: %s not in %s", [concat(", ", sort(missing)), primary]) if {
	some cloud in cfg.clouds
	missing := {s | some s in needs; not s in cfg.services[cloud][primary]}
	count(missing) > 0
}

# 3. Critical workloads need an in-country recovery region in the same cloud.
ruled_out[cloud] := "Rule 3: no in-country recovery region" if {
	spec.criticality == "critical"
	some cloud in cfg.clouds
	not ruled_out_by_services(cloud)
	count({r | some r in cfg.australian_regions; r != primary; cfg.services[cloud][r]}) == 0
}

ruled_out_by_services(cloud) if {
	some s in needs
	not s in cfg.services[cloud][primary]
}

candidates := {c | some c in cfg.clouds; not ruled_out[c]}

# 4 and 5. Gates: sign-offs, not exclusions.
gates contains "Rule 4: critical workload on a material service provider needs risk sign-off and a tested exit plan (CPS 230)" if {
	spec.criticality == "critical"
	spec.materialProvider
}

gates contains "Rule 5: new material arrangement, flag to risk for APRA notice" if {
	spec.materialProvider
	input.kind == "Create"
}

gates contains msg if {
	spec.network.internet == "approved"
	msg := sprintf("Network: a route out to %s needs the network team and security engineering to approve it", [concat(", ", sort(spec.network.destinations))])
}

# 6. Heavy dependencies pull a workload to that system's cloud.
dependency_cloud := c if {
	clouds := {d.cloud | some d in object.get(spec, "dependsOn", []); d.volume == "high"; d.cloud in candidates}
	count(clouds) == 1
	some c in clouds
}

# 7. Concentration: clouds at the critical-workload limit drop out of preference.
over_limit contains c if {
	spec.criticality == "critical"
	some c in candidates
	cfg.critical_workloads[c] >= cfg.critical_limit
}

preferred := candidates - over_limit

# 8. Best fit.
stack := {s | some s in array.concat(object.get(spec, "techStack", []), object.get(spec, "aiServices", []))}

best_fit := "azure" if {
	count(stack & {s | some s in cfg.microsoft_stack}) > 0
} else := "gcp" if {
	spec.workloadType == "data-platform"
} else := "gcp" if {
	count(stack & {s | some s in cfg.data_stack}) > 0
} else := "aws"

# 9. Ties go to the cloud with the most unused committed spend.
by_commitment := c if {
	some c in preferred
	every o in preferred {
		cfg.unused_commitment_usd[c] >= cfg.unused_commitment_usd[o]
	}
}

recommended := dependency_cloud if {
	dependency_cloud in preferred
} else := best_fit if {
	best_fit in preferred
} else := by_commitment

reason := "Rule 6: heavy dependency on a system in this cloud" if {
	recommended == dependency_cloud
} else := "Rule 8: best fit for the workload" if {
	recommended == best_fit
} else := "Rule 9: most unused committed spend"

recommendation := {
	"cloud": recommended,
	"region": primary,
	"recoveryRegion": recovery,
	"decidedBy": reason,
	"ruledOut": ruled_out,
	"overLimit": over_limit,
	"gates": gates,
	"errors": errors,
}
