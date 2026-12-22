#!/usr/bin/env python3
"""Writes the sample plans the policy tests run against: one deliberately insecure plan per
day-one guardrail per cloud (each must be denied or flagged with its GR ID), and one secure
plan per cloud (which must pass clean). Run it after changing a sample; commit the output."""
import json, os, pathlib

root = pathlib.Path(__file__).resolve().parent.parent / "tests" / "policies"
TAGS = {"app-code": "amla", "environment": "prod", "owner": "amla-owners", "company": "bank", "cost-centre": "cc-4521",
        "data-classification": "restricted", "criticality": "critical", "repo": "amla",
        "commit": "0123456789abcdef0123456789abcdef01234567"}

def rc(type_, name, after, actions=("create",)):
    return {"address": f"{type_}.{name}", "type": type_, "name": name,
            "change": {"actions": list(actions), "before": None if "create" in actions else {}, "after": after}}

def plan(*changes):
    return {"format_version": "1.2", "terraform_version": "1.17.3", "resource_changes": list(changes)}

secure = {
  "aws": plan(
    rc("aws_s3_bucket", "data", {"bucket": "amla-prod-syd-bucket", "region": "ap-southeast-2", "tags": TAGS, "tags_all": TAGS}),
    rc("aws_s3_bucket_public_access_block", "data", {"region": "ap-southeast-2", "block_public_acls": True, "block_public_policy": True, "ignore_public_acls": True, "restrict_public_buckets": True}),
    rc("aws_s3_bucket_server_side_encryption_configuration", "data", {"region": "ap-southeast-2", "rule": [{"apply_server_side_encryption_by_default": [{"sse_algorithm": "aws:kms", "kms_master_key_id": "arn:aws:kms:ap-southeast-2:300000000001:key/x"}]}]}),
    rc("aws_bedrock_inference_profile", "haiku", {"name": "amla-prod-syd-haiku", "region": "ap-southeast-2", "tags": TAGS, "tags_all": TAGS}),
  ),
  "azure": plan(
    rc("azurerm_storage_account", "data", {"name": "fincamlprodsyd", "location": "australiaeast", "allow_nested_items_to_be_public": False, "customer_managed_key": [{"key_vault_key_id": "x"}], "tags": TAGS}),
  ),
  "gcp": plan(
    rc("google_storage_bucket", "data", {"name": "amla-prod-syd-bucket", "location": "AUSTRALIA-SOUTHEAST1", "public_access_prevention": "enforced", "encryption": [{"default_kms_key_name": "x"}], "labels": TAGS}),
  ),
}
# GCP locations are upper case in plans; the helper lower-cases them.
secure["gcp"]["resource_changes"][0]["change"]["after"]["location"] = "australia-southeast1"

untagged = {k: v for k, v in TAGS.items() if k not in ("cost-centre", "criticality")}
insecure = {
  "aws": {
    "GR-01": plan(rc("aws_s3_bucket", "us", {"bucket": "x", "region": "us-east-1", "tags": TAGS})),
    "GR-02": plan(rc("aws_instance", "web", {"region": "ap-southeast-2", "associate_public_ip_address": True, "tags": TAGS})),
    "GR-03": plan(rc("aws_s3_bucket_public_access_block", "open", {"region": "ap-southeast-2", "block_public_acls": False, "block_public_policy": True, "ignore_public_acls": True, "restrict_public_buckets": True})),
    "GR-04": plan(rc("aws_s3_bucket_server_side_encryption_configuration", "sse", {"region": "ap-southeast-2", "rule": [{"apply_server_side_encryption_by_default": [{"sse_algorithm": "AES256"}]}]})),
    "GR-05": plan(rc("aws_iam_user_policy_attachment", "admin", {"user": "alice", "policy_arn": "arn:aws:iam::aws:policy/AdministratorAccess"})),
    "GR-06": plan(rc("aws_cloudtrail", "trail", {"region": "ap-southeast-2", "enable_logging": False, "tags": TAGS})),
    "GR-07": plan(rc("aws_s3_bucket", "untagged", {"bucket": "x", "region": "ap-southeast-2", "tags": untagged})),
    "GR-08": plan(rc("aws_s3_bucket", "sgp", {"bucket": "x", "region": "ap-southeast-1", "tags": TAGS})),
    "GR-09": plan(rc("aws_iam_access_key", "key", {"user": "ci"})),
    "GR-13": plan(rc("aws_bedrock_inference_profile", "haiku", {"region": "ap-southeast-2", "name": "haiku", "tags": TAGS, "tags_all": TAGS})),
  },
  "azure": {
    "GR-01": plan(rc("azurerm_storage_account", "us", {"location": "eastus", "allow_nested_items_to_be_public": False, "customer_managed_key": [{}], "tags": TAGS})),
    "GR-02": plan(rc("azurerm_public_ip", "pip", {"location": "australiaeast", "tags": TAGS})),
    "GR-03": plan(rc("azurerm_storage_account", "public", {"location": "australiaeast", "allow_nested_items_to_be_public": True, "customer_managed_key": [{}], "tags": TAGS})),
    "GR-04": plan(rc("azurerm_storage_account", "pmk", {"location": "australiaeast", "allow_nested_items_to_be_public": False, "customer_managed_key": [], "tags": TAGS})),
    "GR-05": plan(rc("azurerm_role_assignment", "owner", {"role_definition_name": "Contributor", "principal_type": "User", "principal_id": "x", "scope": "/subscriptions/x"})),
    "GR-06": plan(rc("azurerm_monitor_diagnostic_setting", "diag", {"name": "x"}, actions=("delete",))),
    "GR-07": plan(rc("azurerm_storage_account", "untagged", {"location": "australiaeast", "allow_nested_items_to_be_public": False, "customer_managed_key": [{}], "tags": untagged})),
    "GR-08": plan(rc("azurerm_storage_account", "sea", {"location": "southeastasia", "allow_nested_items_to_be_public": False, "customer_managed_key": [{}], "tags": TAGS})),
    "GR-09": plan(rc("azuread_application_password", "secret", {"application_id": "x"})),
  },
  "gcp": {
    "GR-01": plan(rc("google_storage_bucket", "us", {"location": "us-central1", "public_access_prevention": "enforced", "encryption": [{}], "labels": TAGS})),
    "GR-02": plan(rc("google_compute_instance", "vm", {"zone": "australia-southeast1-a", "network_interface": [{"access_config": [{"nat_ip": ""}]}], "labels": TAGS})),
    "GR-03": plan(rc("google_storage_bucket", "public", {"location": "australia-southeast1", "public_access_prevention": "inherited", "encryption": [{}], "labels": TAGS})),
    "GR-04": plan(rc("google_storage_bucket", "gmek", {"location": "australia-southeast1", "public_access_prevention": "enforced", "encryption": [], "labels": TAGS})),
    "GR-05": plan(rc("google_project_iam_member", "editor", {"project": "x", "role": "roles/editor", "member": "user:alice@reef.example.com"})),
    "GR-06": plan(rc("google_logging_project_exclusion", "drop", {"project": "x", "filter": "severity<ERROR"})),
    "GR-07": plan(rc("google_storage_bucket", "unlabelled", {"location": "australia-southeast1", "public_access_prevention": "enforced", "encryption": [{}], "labels": untagged})),
    "GR-08": plan(rc("google_storage_bucket", "sgp", {"location": "asia-southeast1", "public_access_prevention": "enforced", "encryption": [{}], "labels": TAGS})),
    "GR-09": plan(rc("google_service_account_key", "key", {"service_account_id": "x"})),
  },
}

for cloud, p in secure.items():
    d = root / "secure"; d.mkdir(parents=True, exist_ok=True)
    (d / f"{cloud}.json").write_text(json.dumps(p, indent=2) + "\n")
for cloud, samples in insecure.items():
    d = root / "insecure" / cloud; d.mkdir(parents=True, exist_ok=True)
    for gr, p in samples.items():
        (d / f"{gr}.json").write_text(json.dumps(p, indent=2) + "\n")
print("wrote", sum(len(s) for s in insecure.values()), "insecure and", len(secure), "secure samples")
