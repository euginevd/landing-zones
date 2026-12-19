#!/usr/bin/env bash
# Stop hook: runs the quick checks on folders changed in the working tree.
# Exit code 2 sends the failure back to the agent so it fixes it before finishing.
set -uo pipefail
cd "${CLAUDE_PROJECT_DIR:-.}" || exit 1
dirs=$(git diff --name-only HEAD -- '*.tf' '*.tftest.hcl' 2>/dev/null | xargs -r -n1 dirname | sed 's#/tests$##' | sort -u)
[ -z "$dirs" ] && exit 0
fail=0
for d in $dirs; do
  [ -d "$d" ] || continue
  terraform -chdir="$d" fmt -check -recursive >/dev/null || { echo "fmt: $d" >&2; fail=1; }
  terraform -chdir="$d" init -backend=false -input=false >/dev/null 2>&1 && \
    terraform -chdir="$d" validate -no-color >/dev/null 2>&1 || { echo "validate: $d" >&2; fail=1; }
done
[ $fail -eq 0 ] || exit 2
