# Tests

- `modules/mocks/`: shared mock data for `mock_provider` blocks, with fictional IDs. Module, layer and tenant tests live next to their code in `tests/` subfolders and load these mocks.
- `policies/`: sample plans (secure and deliberately insecure) for the OPA and Checkov policy tests.

Run everything with `scripts/check.sh` and `scripts/policy-test.sh`.
