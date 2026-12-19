#!/usr/bin/env bash
# Runs terraform fmt -check, init (no backend), validate and test in every Terraform folder
# under the given paths (default: the whole repo). Tests use mocked providers, so no cloud
# access is needed.
#
#   scripts/check.sh                   # everything
#   scripts/check.sh platform/aws      # one tree
#   scripts/check.sh --changed         # folders changed since origin/main
set -uo pipefail
cd "$(git rev-parse --show-toplevel)" || exit 1
export CHECKPOINT_DISABLE=1 TF_IN_AUTOMATION=1
export TF_PLUGIN_CACHE_DIR="${TF_PLUGIN_CACHE_DIR:-$HOME/.terraform.d/plugin-cache}"
export TF_PLUGIN_CACHE_MAY_BREAK_DEPENDENCY_LOCK_FILE=true
mkdir -p "$TF_PLUGIN_CACHE_DIR"

roots=("$@"); [ ${#roots[@]} -eq 0 ] && roots=(modules blueprints platform tenants)
list_dirs() {
  find "$@" -type f -name '*.tf' -not -path '*/.terraform/*' -not -path '*/tests/*' -not -path '*/examples/*' -print0 2>/dev/null \
    | xargs -0 -r -n1 dirname | sort -u
}
if [ "${roots[0]}" = "--changed" ]; then
  base=$(git merge-base HEAD origin/main 2>/dev/null || echo HEAD~1)
  mapfile -t dirs < <(git diff --name-only "$base" -- '*.tf' '*.tftest.hcl' '*.tfmock.hcl' | xargs -r -n1 dirname | sed -E 's#/tests(/.*)?$##' | sort -u | while read -r d; do [ -d "$d" ] && list_dirs "$d"; done | sort -u)
else
  mapfile -t dirs < <(list_dirs "${roots[@]}")
fi

pass=0; fail=0; failed=()
for d in "${dirs[@]}"; do
  log=$(mktemp)
  if terraform -chdir="$d" fmt -check -recursive >"$log" 2>&1 \
    && terraform -chdir="$d" init -backend=false -input=false -no-color >>"$log" 2>&1 \
    && terraform -chdir="$d" validate -no-color >>"$log" 2>&1 \
    && { [ ! -d "$d/tests" ] || terraform -chdir="$d" test -no-color >>"$log" 2>&1; }; then
    pass=$((pass+1)); printf 'ok    %s\n' "$d"
  else
    fail=$((fail+1)); failed+=("$d"); printf 'FAIL  %s\n' "$d"; tail -40 "$log" | sed 's/^/      /'
  fi
  rm -f "$log"
done
printf '\n%d passed, %d failed\n' "$pass" "$fail"
[ "$fail" -eq 0 ] || { printf '  %s\n' "${failed[@]}"; exit 1; }
