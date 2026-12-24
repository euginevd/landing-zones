"""Tests for scripts/pipeline/verify-tenant.py: good states pass, deliberately broken ones fail. Run by policy-test.sh."""
import copy
import importlib.util
import json
import pathlib
import unittest
import unittest.mock

ROOT = pathlib.Path(__file__).resolve().parents[2]
spec = importlib.util.spec_from_file_location("verify_tenant", ROOT / "scripts/pipeline/verify-tenant.py")
vt = importlib.util.module_from_spec(spec)
spec.loader.exec_module(vt)
vt.REQUESTS = [ROOT / "requests/teams", ROOT / "tests/requests"]  # no real tenant runs on Azure or Google Cloud


def state(*resources):
    return {"values": {"root_module": {"child_modules": [{"resources": [
        {"type": t, "mode": m, "values": v} for t, m, v in resources]}]}}}


def tags(app, env, owner, cc, dc, crit):
    return {"app-code": app, "environment": env, "owner": owner, "company": "bank", "cost-centre": cc, "data-classification": dc, "criticality": crit, "repo": app}


AWS = state(
    ("terraform_remote_state", "data", {"outputs": {"ou_ids": {"workloads_prod": "ou-abcd-prod0001", "suspended": "ou-abcd-susp0001"}}}),
    ("terraform_remote_state", "data", {"outputs": {"policy_ids": {"lz-scp-data-residency": "p-gr08mock"}}}),
    ("aws_organizations_account", "managed", {"parent_id": "ou-abcd-prod0001", "tags": tags("amla", "prod", "amla-owners", "cc-4521", "restricted", "important")}),
    ("aws_organizations_policy_attachment", "managed", {"policy_id": "p-gr08mock"}),
    ("aws_iam_role", "managed", {"name": "amla-prod-deploy", "assume_role_policy": json.dumps({"Statement": [{"Condition": {"StringEquals": {
        "token.actions.githubusercontent.com:aud": "sts.amazonaws.com", "token.actions.githubusercontent.com:sub": ["repo:reef/aml-agents:environment:prod"]}}}]})}),
    ("aws_budgets_budget", "managed", {"limit_amount": "6500"}),
)
AZURE = state(
    ("azapi_resource_action", "managed", {"type": "Microsoft.Management/managementGroups/subscriptions@2021-04-01", "resource_id": "/providers/Microsoft.Management/managementGroups/reef-corp/subscriptions/00000000-0000-0000-0000-000000000201"}),
    ("azapi_update_resource", "managed", {"type": "Microsoft.Resources/tags@2022-09-01", "body": {"properties": {"tags": tags("frda", "prod", "frda-owners", "cc-4610", "restricted", "important")}}}),
    ("azapi_resource", "managed", {"type": "Microsoft.ManagedIdentity/userAssignedIdentities/federatedIdentityCredentials@2023-01-31", "body": {"properties": {"subject": "repo:reef/frda:environment:prod"}}}),
    ("azapi_resource", "managed", {"type": "Microsoft.Consumption/budgets@2021-10-01", "body": {"properties": {"amount": 5000}}}),
)
GCP = state(
    ("terraform_remote_state", "data", {"outputs": {"folders": {"value": {"production": "folders/200000000003", "decommissioned": "folders/200000000009"}}}}),
    ("google_project", "managed", {"folder_id": "200000000003", "labels": tags("doca", "prod", "doca-owners", "cc-4630", "restricted", "standard")}),
    ("google_service_account_iam_member", "managed", {"role": "roles/iam.workloadIdentityUser", "member": "principal://iam.googleapis.com/projects/1/locations/global/workloadIdentityPools/github/subject/repo:reef/doca:environment:prod"}),
    ("google_billing_budget", "managed", {}),
)


def values(st, rtype):
    return [r["values"] for r in st["values"]["root_module"]["child_modules"][0]["resources"] if r["type"] == rtype]


class Verify(unittest.TestCase):
    def failed(self, root, st):
        return sorted(name for name, (ok, _) in vt.verify(root, st).items() if not ok)

    def test_good_states_pass(self):
        for root, st in (("tenants/amla/aws/prod/sydney", AWS), ("tenants/frda/azure/prod/sydney", AZURE), ("tenants/doca/gcp/prod/sydney", GCP)):
            with self.subTest(root=root):
                self.assertEqual(self.failed(root, st), [])

    def test_broken_aws(self):
        st = copy.deepcopy(AWS)
        values(st, "aws_organizations_account")[0]["parent_id"] = "ou-abcd-nonp0001"
        values(st, "aws_organizations_account")[0]["tags"].pop("cost-centre")
        values(st, "aws_iam_role")[0]["assume_role_policy"] = json.dumps({"Statement": [{"Condition": {"StringLike": {"token.actions.githubusercontent.com:sub": "repo:reef/*"}}}]})
        st["values"]["root_module"]["child_modules"][0]["resources"] = [r for r in st["values"]["root_module"]["child_modules"][0]["resources"] if r["type"] not in ("aws_organizations_policy_attachment", "aws_budgets_budget")]
        self.assertEqual(self.failed("tenants/amla/aws/prod/sydney", st), [
            "Account in its OU", "Budget", "Deploy identity trusts only the team repo", "Guardrails attached", "Mandatory tags"])

    def test_confidential_account_needs_gr08(self):
        load = vt.yaml.safe_load
        for data_class, expected in (("confidential", ["Guardrails attached"]), ("internal", [])):
            def request(stream, data_class=data_class):
                doc = load(stream)
                if isinstance(doc, dict) and doc.get("spec", {}).get("app") == "amla":
                    doc["spec"].update(customerData=False, dataClass=data_class)
                return doc
            st = copy.deepcopy(AWS)
            values(st, "aws_organizations_account")[0]["tags"]["data-classification"] = data_class
            st["values"]["root_module"]["child_modules"][0]["resources"] = [r for r in st["values"]["root_module"]["child_modules"][0]["resources"] if r["type"] != "aws_organizations_policy_attachment"]
            with self.subTest(data_class=data_class), unittest.mock.patch.object(vt.yaml, "safe_load", request):
                self.assertEqual(self.failed("tenants/amla/aws/prod/sydney", st), expected)

    def test_deploy_role_must_trust_the_repo_in_the_request(self):
        st = copy.deepcopy(AWS)
        role = values(st, "aws_iam_role")[0]
        role["assume_role_policy"] = role["assume_role_policy"].replace("reef/aml-agents", "reef/amla")
        self.assertEqual(self.failed("tenants/amla/aws/prod/sydney", st), ["Deploy identity trusts only the team repo"])

    def test_broken_azure(self):
        st = copy.deepcopy(AZURE)
        values(st, "azapi_resource_action")[0]["resource_id"] = "/providers/Microsoft.Management/managementGroups/reef-sandbox/subscriptions/00000000-0000-0000-0000-000000000201"
        values(st, "azapi_resource")[0]["body"]["properties"]["subject"] = "repo:reef/other:environment:prod"
        self.assertEqual(self.failed("tenants/frda/azure/prod/sydney", st), ["Deploy identity trusts only the team repo", "Subscription in its management group"])

    def test_broken_gcp(self):
        st = copy.deepcopy(GCP)
        values(st, "google_project")[0]["folder_id"] = "200000000005"
        values(st, "google_project")[0]["labels"]["environment"] = "dev"
        self.assertEqual(self.failed("tenants/doca/gcp/prod/sydney", st), ["Mandatory tags", "Project in its folder"])


if __name__ == "__main__":
    unittest.main()
