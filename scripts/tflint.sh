#!/usr/bin/env bash
# Runs tflint in every Terraform folder (or only changed ones with --changed).
set -uo pipefail
cd "$(git rev-parse --show-toplevel)"
if [ "${1:-}" = "--changed" ]; then
  base=$(git merge-base HEAD origin/main 2>/dev/null || echo HEAD~1)
  mapfile -t dirs < <(git diff --name-only "$base" -- '*.tf' | xargs -r -n1 dirname | sort -u)
else
  mapfile -t dirs < <(find modules blueprints platform tenants -name '*.tf' -not -path '*/.terraform/*' -not -path '*/tests/*' | xargs -r -n1 dirname | sort -u)
fi
tflint --init --config "$PWD/.tflint.hcl" >/dev/null
rc=0
for d in "${dirs[@]}"; do tflint --chdir="$d" --config "$PWD/.tflint.hcl" || rc=1; done
exit $rc
