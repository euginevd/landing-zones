# Lessons learned

Things that went wrong or surprised us, so the next person or agent doesn't repeat them. Newest first.

## 2026-12-19: bootstrap build

- The registry at registry.terraform.io may be unreachable from locked-down build sandboxes. Providers can be mirrored from releases.hashicorp.com into a filesystem mirror, and vendor modules sourced from Git with a pinned tag instead of the registry.
- `terraform test` can't expect a failure from a variable inside a child module (`module.x.var.y`). Validate the input again at the root, or use a precondition on a resource, and expect that.
- Import blocks can't import into a mock provider. Add an `override_resource` for the imported resource with `override_during = plan`, and test with `command = plan`.
- A test that applies a resource with `prevent_destroy`, followed by a run that would remove it (for example by unsetting the variable that creates it), fails at teardown. Put the runs that create it last in the file.
- Mocked values are random strings, so IAM member validation fails on a mocked `member` attribute. Build members from `email` (`"serviceAccount:${...email}"`) instead.
- List and tuple values don't compare equal in assertions. Compare with `one()`, an index or `join()`.
- Several provider schemas are strict even under mocks (azapi bodies especially). Check the schema of each new resource before writing it.
- Tenants call blueprints pinned to a commit, so a change to blueprints and tenants takes two pull requests: merge the blueprints, then re-pin `BLUEPRINT_VERSIONS` to that merge and regenerate the tenants.
