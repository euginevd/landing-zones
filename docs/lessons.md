# Lessons learned

Things that went wrong or surprised us, so the next person or agent doesn't repeat them. Newest first.

## 2026-12-23: Sentinel feeds

- S3 event notifications filter by prefix and suffix only. Logs written at the bucket root (`AWSLogs/<account>/vpcflowlogs/...`) can't be told apart from DNS query logs in the same tree, so each feed needs its own top-level prefix.
- A Defender for Cloud automation (continuous export) only applies inside its own subscription, and `azurerm_security_center_automation` is tied to one provider's subscription. Export from many subscriptions goes through `azapi_resource` per subscription, or a policy.
- Runs in a `.tftest.hcl` file share state: a run-level `override_resource` doesn't change a resource an earlier run already created. The shared mocks also give every Log Analytics workspace the same ID, so a test that one thing targets the Sentinel workspace passed when it pointed at the operations one. Give the resource its own ID at file level, and break the code once to see the test fail.

## 2026-12-23: detections as code

- `scripts/affected.py` finds the files a folder reads only from a plain quoted path like `"${path.module}/../../../detections"`; a path with a second `${...}` in it is invisible, so a change to the files wouldn't rerun that folder's tests. Put the folder in a local and build file paths from it.
- In `terraform test`, `keys(map) == sort([...])` and `sort(list) == [...]` fail with "LHS and RHS values are of different types" (list against tuple) even when the values match. Compare `jsonencode()` of both sides.

## 2026-12-23: clean recovery

- A restore path needs more than an isolated target. The first build gave Google Cloud's recovery group Restore User while the GR-14 deny policy on the central vault blocked it, gave the vault's service agent no role in the target project, and left AWS with no restore role in `sec-recovery`. Walk each restore through the cloud's documented roles on both sides, and test the grants.
- Every guardrail exempts break-glass, but the people restoring into `sec-recovery` use break-glass, so the same exemption would hand them the network path the account exists to remove. Ask who the exemption is for before copying it.
- Denying public IPs and NAT doesn't stop Azure VMs reaching the internet: subnets with default outbound access still do. Require private subnets too.

## 2026-12-22: switching on the checks

- An Actions allow-list built from the `uses:` lines misses the actions those actions call (`zizmor-action` calls `upload-sarif` at another SHA; `trivy-action` calls `setup-trivy` and `actions/cache`). Run each workflow once after setting the list, and add what its log says is blocked.
- `terraform init $(backend.sh ...)` relied on word splitting and ran `init` with no backend if the script failed. Read the flags into an array from a separate assignment, so `bash -e` stops on a bad root.
- Semgrep's Terraform rules flag Key Vault keys without a fixed `expiration_date`, XKS keys without rotation and buckets without usage logs, even where `rotation_policy`, the external key manager or org-wide Data Access logs cover it. Each suppression names the rule and the reason on the line above the resource.
- `trivy-action` with `format: sarif` drops `severity` and reports every level unless `limit-severities-for-sarif: true`, so `exit-code: 1` failed on LOW findings that a local `trivy config --severity HIGH,CRITICAL` never shows. When the action and the CLI disagree, read the action's log line ("Building SARIF report with all severities").
- `retire.yml` passed `--whole` through an unquoted `$(...)`; it is now an array set from `jq -e`, the same fix as the backend flags.

## 2026-12-22: model profiles

- Not every name can be enforced in IAM. `bedrock:CreateInferenceProfile` has condition keys for tags only, and a profile's ARN holds a random ID. Check the service's condition keys before promising a naming rule in the cloud; otherwise check it on the plan.
- A plan sets `tags` to null when a resource gets its tags from the provider's `default_tags`. The OPA tag helper failed on that and skipped the GR-07 check without an error. Test policies with the null a real plan holds.

## 2026-12-20: README

- Test counts typed into the README by hand fell behind as tests were added (it said 226 runs; there are now 288 run blocks). Counts now come from `scripts/readme-counts.py`, checked in the policy tests.

## 2026-12-20: agent evaluation

- `aws:ViaAWSService` is only true when a service calls with the caller's own credentials. A service that assumes a role (AgentCore Evaluations, batch inference) calls as that role, from outside any VPC, so an endpoint-only SCP refuses it. Check how each new service calls a model before relying on that condition.

## 2026-12-19: app roles

- The team deploy role had PowerUserAccess, which leaves out IAM, while the team repo's Terraform made a dozen roles. Mocked tests can't see a missing IAM permission. When a module or template creates a resource type, check the deploy role can create it.

## 2026-12-19: network vending

- A shared resource is only useful once its consumers can reach it. The hub had IPAM pools, a core network and endpoints, but the pools' tag rule refused dev and test VPCs and the core network wasn't shared with any team account. Build the first consumer alongside the hub.
- An interface endpoint's private DNS name isn't always its service name. ECR answers on `api.ecr.<region>` and `<account>.dkr.ecr.<region>`, not `ecr.api` and `ecr.dkr`. Check the service's endpoint page before making the private zone.

## 2026-12-19: pipeline audit

- A check that passes on sample plans proves nothing about real ones unless the workflow runs it. The OPA guardrails were tested but never called on a plan; `scripts/pipeline/plan-policy.sh` now runs in both places.
- Find the folders a module change touches by following module calls all the way down. Matching only the root's own text missed roots that use a module through another module.
- In a workflow step, `test && command` as the last line fails the step when the test is false. Use `if`.
- Check both ends of a cross-account path. Accounts forwarded break-glass use to an event bus nothing created, and the alarm topic used the AWS-managed SNS key, which EventBridge can't publish to. Both passed every test.
- Turning off public access is half a control. Every private store also needs an endpoint, a runner that can reach it, and a way to do the first build.
- A service agent that writes to an encrypted topic or bucket needs the key granted to it first. Mocked tests pass without the grant; a real apply fails.
- Approved AI models expire. Check each vendor's retirement and data residency pages whenever the GR-13 lists are touched, and at least quarterly.

## 2026-12-19: bootstrap build

- The registry at registry.terraform.io may be unreachable from locked-down build sandboxes. Providers can be mirrored from releases.hashicorp.com into a filesystem mirror, and vendor modules sourced from Git with a pinned tag instead of the registry.
- `terraform test` can't expect a failure from a variable inside a child module (`module.x.var.y`). Validate the input again at the root, or use a precondition on a resource, and expect that.
- Import blocks can't import into a mock provider. Add an `override_resource` for the imported resource with `override_during = plan`, and test with `command = plan`.
- A test that applies a resource with `prevent_destroy`, followed by a run that would remove it (for example by unsetting the variable that creates it), fails at teardown. Put the runs that create it last in the file.
- Mocked values are random strings, so IAM member validation fails on a mocked `member` attribute. Build members from `email` (`"serviceAccount:${...email}"`) instead.
- List and tuple values don't compare equal in assertions. Compare with `one()`, an index or `join()`.
- Several provider schemas are strict even under mocks (azapi bodies especially). Check the schema of each new resource before writing it.
- Tenants call blueprints pinned to a commit, so a change to blueprints and tenants takes two pull requests: merge the blueprints, then re-pin `BLUEPRINT_VERSIONS` to that merge and regenerate the tenants.
- The team repo templates passed JSON tags as `-var="tags=${{ vars.TAGS_JSON }}"`. The shell strips the JSON's inner quotes, so the value would never have parsed. Pass workflow values through `env` (`TF_VAR_tags`), which also closes the script injection path; `check-trust-boundaries.py` now refuses `${{ }}` inside `run`.
- Global resources are shared from us-east-1 (Cloud WAN core networks through RAM), so the GR-01 region deny has to let those RAM calls through. A new shared interface endpoint needs its service on the GR-11 approved list too, or teams can resolve it but not call it.
- A check must tell "nothing to do" from "couldn't work it out". `mapfile < <(cmd)` and `cmd && fail` both hid tool failures as passes (check.sh, the plan-gate tests). Capture the exit code, expect the specific result (exit 1 and the GR ID), and give tooling errors their own exit code (2).
- A setting that depends on "protected branches" may only count classic branch protection, not rulesets. Name the branch instead.
