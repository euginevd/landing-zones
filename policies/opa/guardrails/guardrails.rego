# Day-one guardrails GR-01 to GR-09 as plan checks, the same rule for every cloud.
# The native controls (SCPs, Azure Policy, org policies) enforce them in the cloud; these catch
# the same mistakes in a pull request, before anything is applied.
package guardrails

import data.lib.plan
import rego.v1

allowed_regions := {"sydney", "melbourne", "singapore", "global", "australia"}

australian_regions := {"sydney", "melbourne", "australia"}

day_ns := ((24 * 60) * 60) * 1000000000

required_tags := {"app-code", "environment", "owner", "company", "cost-centre", "data-classification", "criticality"}

# Resource types that carry tags or labels and must have all seven.
taggable(rc) if {
	plan.cloud(rc) == "aws"
	"tags" in object.keys(plan.after(rc))
}

taggable(rc) if {
	plan.cloud(rc) == "azure"
	"tags" in object.keys(plan.after(rc))
	not rc.type in {"azurerm_resource_group_policy_assignment", "azurerm_management_group_policy_assignment"}
}

taggable(rc) if {
	plan.cloud(rc) == "gcp"
	"labels" in object.keys(plan.after(rc))
}

# GR-01 Allowed regions only
deny contains msg if {
	some rc in plan.changes
	r := plan.region(rc)
	not r in allowed_regions
	msg := sprintf("GR-01 %s is in %s, outside the allowed regions", [rc.address, r])
}

# GR-02 No direct internet
deny contains msg if {
	some rc in plan.changes
	rc.type == "aws_instance"
	plan.after(rc).associate_public_ip_address == true
	msg := sprintf("GR-02 %s gets a public IP", [rc.address])
}

deny contains msg if {
	some rc in plan.changes
	rc.type in {"aws_internet_gateway", "aws_egress_only_internet_gateway"}
	not plan.tags(rc)["lz-network-hub"] == "true"
	msg := sprintf("GR-02 %s is an internet gateway outside infra-network", [rc.address])
}

deny contains msg if {
	some rc in plan.changes
	rc.type == "aws_subnet"
	plan.after(rc).map_public_ip_on_launch == true
	msg := sprintf("GR-02 %s hands out public IPs", [rc.address])
}

deny contains msg if {
	some rc in plan.changes
	rc.type == "azurerm_public_ip"
	not plan.tags(rc)["lz-network-hub"] == "true"
	msg := sprintf("GR-02 %s is a public IP outside the connectivity subscription", [rc.address])
}

deny contains msg if {
	some rc in plan.changes
	rc.type == "google_compute_instance"
	some ni in plan.after(rc).network_interface
	count(object.get(ni, "access_config", [])) > 0
	msg := sprintf("GR-02 %s has an external IP", [rc.address])
}

# GR-03 No public storage
deny contains msg if {
	some rc in plan.changes
	rc.type == "aws_s3_bucket_public_access_block"
	some k in ["block_public_acls", "block_public_policy", "ignore_public_acls", "restrict_public_buckets"]
	plan.after(rc)[k] == false
	msg := sprintf("GR-03 %s turns off %s", [rc.address, k])
}

deny contains msg if {
	some rc in plan.changes
	rc.type == "aws_s3_bucket_acl"
	plan.after(rc).acl in {"public-read", "public-read-write", "authenticated-read"}
	msg := sprintf("GR-03 %s makes a bucket public", [rc.address])
}

deny contains msg if {
	some rc in plan.changes
	rc.type == "azurerm_storage_account"
	plan.after(rc).allow_nested_items_to_be_public == true
	msg := sprintf("GR-03 %s allows public blob access", [rc.address])
}

deny contains msg if {
	some rc in plan.changes
	rc.type == "google_storage_bucket"
	plan.after(rc).public_access_prevention != "enforced"
	msg := sprintf("GR-03 %s doesn't enforce public access prevention", [rc.address])
}

deny contains msg if {
	some rc in plan.changes
	rc.type in {"google_storage_bucket_iam_member", "google_storage_bucket_iam_binding"}
	some m in object.get(plan.after(rc), "members", [object.get(plan.after(rc), "member", "")])
	m in {"allUsers", "allAuthenticatedUsers"}
	msg := sprintf("GR-03 %s grants public access", [rc.address])
}

# GR-04 Encryption with group-owned keys (detective: flagged, not blocked)
warn contains msg if {
	some rc in plan.changes
	rc.type == "aws_s3_bucket_server_side_encryption_configuration"
	some rule in plan.after(rc).rule
	some d in rule.apply_server_side_encryption_by_default
	d.sse_algorithm != "aws:kms"
	msg := sprintf("GR-04 %s isn't encrypted with a customer-managed key", [rc.address])
}

warn contains msg if {
	some rc in plan.changes
	rc.type == "aws_ebs_volume"
	not plan.after(rc).kms_key_id
	msg := sprintf("GR-04 %s has no customer-managed key", [rc.address])
}

warn contains msg if {
	some rc in plan.changes
	rc.type == "azurerm_storage_account"
	count(object.get(plan.after(rc), "customer_managed_key", [])) == 0
	msg := sprintf("GR-04 %s has no customer-managed key", [rc.address])
}

warn contains msg if {
	some rc in plan.changes
	rc.type == "google_storage_bucket"
	count(object.get(plan.after(rc), "encryption", [])) == 0
	msg := sprintf("GR-04 %s has no customer-managed key", [rc.address])
}

# GR-05 Only the pipeline writes: no write roles for people
write_roles := {"Owner", "Contributor", "User Access Administrator", "roles/owner", "roles/editor"}

deny contains msg if {
	some rc in plan.changes
	rc.type == "azurerm_role_assignment"
	plan.after(rc).role_definition_name in write_roles
	plan.after(rc).principal_type in {"User", "Group"}
	msg := sprintf("GR-05 %s gives people write access", [rc.address])
}

deny contains msg if {
	some rc in plan.changes
	rc.type in {"google_project_iam_member", "google_folder_iam_member", "google_organization_iam_member"}
	plan.after(rc).role in write_roles
	regex.match(`^(user|group):`, plan.after(rc).member)
	msg := sprintf("GR-05 %s gives people write access", [rc.address])
}

deny contains msg if {
	some rc in plan.changes
	rc.type in {"aws_iam_user_policy_attachment", "aws_iam_group_policy_attachment"}
	endswith(plan.after(rc).policy_arn, "/AdministratorAccess")
	msg := sprintf("GR-05 %s gives people admin access", [rc.address])
}

# GR-06 Logs can't be turned off
deny contains msg if {
	some rc in plan.changes
	rc.type == "aws_cloudtrail"
	plan.after(rc).enable_logging == false
	msg := sprintf("GR-06 %s turns logging off", [rc.address])
}

deny contains msg if {
	some rc in plan.changes
	rc.type in {"google_logging_project_exclusion", "google_logging_folder_exclusion", "google_logging_organization_exclusion"}
	msg := sprintf("GR-06 %s excludes logs", [rc.address])
}

deny contains msg if {
	some rc in input.resource_changes
	"delete" in rc.change.actions
	rc.type in {"aws_cloudtrail", "aws_flow_log", "azurerm_monitor_diagnostic_setting", "google_logging_organization_sink", "google_logging_folder_sink"}
	msg := sprintf("GR-06 %s deletes a log setting", [rc.address])
}

# GR-07 Required tags
deny contains msg if {
	some rc in plan.changes
	taggable(rc)
	missing := required_tags - object.keys(plan.tags(rc))
	count(missing) > 0
	msg := sprintf("GR-07 %s is missing tags %v", [rc.address, sort(missing)])
}

# GR-07 The app-code tag is a four-letter app code from the CMDB
deny contains msg if {
	some rc in plan.changes
	taggable(rc)
	app := plan.tags(rc)["app-code"]
	not regex.match(`^[a-z]{4}$`, app)
	msg := sprintf("GR-07 %s has app-code tag %q, not a four-letter app code", [rc.address, app])
}

# GR-07 A temporary resource goes, or gets a later date, once its expiry has passed
deny contains msg if {
	some rc in input.resource_changes # unchanged resources too
	rc.change.after != null
	expiry := plan.tags(rc).expiry
	time.parse_ns("2006-01-02", expiry) + day_ns <= time.now_ns()
	msg := sprintf("GR-07 %s expired on %s: remove it or set a later date", [rc.address, expiry])
}

# GR-08 Customer data stays in Australia, and so does everything else confidential or restricted (decision 0083)
deny contains msg if {
	some rc in plan.changes
	class := plan.tags(rc)["data-classification"]
	class in {"confidential", "restricted"}
	r := plan.region(rc)
	not r in australian_regions
	r != "global"
	msg := sprintf("GR-08 %s holds %s data in %s", [rc.address, class, r])
}

# GR-09 No long-lived keys
deny contains msg if {
	some rc in plan.changes
	rc.type in {"aws_iam_access_key", "azuread_application_password", "azuread_service_principal_password", "google_service_account_key", "azurerm_storage_account_sas"}
	msg := sprintf("GR-09 %s is a long-lived key", [rc.address])
}

# GR-13 A model profile is named for its app and environment (decision aws/0026). IAM can force its tags but not its name.
deny contains msg if {
	some rc in plan.changes
	rc.type == "aws_bedrock_inference_profile"
	prefix := sprintf("%s-%s-", [object.get(plan.tags(rc), "app-code", "?"), object.get(plan.tags(rc), "environment", "?")])
	not startswith(plan.after(rc).name, prefix)
	msg := sprintf("GR-13 %s is named %q, not %s*", [rc.address, plan.after(rc).name, prefix])
}
