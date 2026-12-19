# Skill: work a build step

1. Read the issue, then the spec section it links to, then the "done when".
2. Find the layer folder (`platform/<cloud>/<nn>-<name>/`) and any modules it needs under `modules/<cloud>/`.
3. Write modules first, each with `tests/*.tftest.hcl` using `mock_provider` and the shared mocks in `tests/modules/mocks/`.
4. Write the layer, calling the modules, with a test that proves each "done when" item against the plan (an assertion per item).
5. Run `scripts/check.sh <folder>` for every folder you touched, and `scripts/policy-test.sh` if you touched policies.
6. Open a pull request with `Closes #n` and paste the test summary.
