# Helpers over `terraform show -json` plan output.
package lib.plan

import rego.v1

# Resources being created or updated, with their planned values.
changes contains rc if {
	some rc in input.resource_changes
	some action in rc.change.actions
	action in {"create", "update"}
}

after(rc) := rc.change.after

cloud(rc) := "aws" if startswith(rc.type, "aws_")

cloud(rc) := "azure" if startswith(rc.type, "azurerm_")

cloud(rc) := "azure" if startswith(rc.type, "azapi_")

cloud(rc) := "gcp" if startswith(rc.type, "google_")

# Tags or labels, whichever the cloud uses. AWS default_tags show up in tags_all, and leave tags null when they're the only ones.
tags(rc) := object.union(tag_map(rc, "tags"), tag_map(rc, "tags_all")) if cloud(rc) == "aws"

tag_map(rc, key) := m if {
	m := object.get(after(rc), key, {})
	is_object(m)
} else := {}

tags(rc) := object.get(after(rc), "tags", {}) if cloud(rc) == "azure"

tags(rc) := object.get(after(rc), "labels", {}) if cloud(rc) == "gcp"

# Region of a resource, normalised to the region folder name.
region_names := {
	"ap-southeast-2": "sydney", "ap-southeast-4": "melbourne", "ap-southeast-1": "singapore",
	"australiaeast": "sydney", "australiasoutheast": "melbourne", "southeastasia": "singapore",
	"australia-southeast1": "sydney", "australia-southeast2": "melbourne", "asia-southeast1": "singapore",
	"global": "global", "australia": "australia",
}

raw_region(rc) := after(rc).region if after(rc).region

raw_region(rc) := lower(replace(after(rc).location, " ", "")) if {
	not after(rc).region
	after(rc).location
}

region(rc) := object.get(region_names, raw_region(rc), raw_region(rc))
