#!/usr/bin/env bash
# Runs terraform fmt -check, init (no backend), validate and test in every Terraform folder
# under the given paths (default: the whole repo). Tests use mocked providers, so no cloud
# access is needed.
#
#   scripts/check.sh                   # everything
#   scripts/check.sh platform/aws      # one tree
#   scripts/check.sh --changed         # folders affected since main (scripts/affected.py)
#   scripts/check.sh --changed <base>  # ... since another commit
set -uo pipefail
cd "$(git rev-parse --show-toplevel)" || exit 1
export CHECKPOINT_DISABLE=1 TF_IN_AUTOMATION=1
export TF_PLUGIN_CACHE_DIR="${TF_PLUGIN_CACHE_DIR:-$HOME/.terraform.d/plugin-cache}"
# Needed while lock files aren't committed: without it, init skips the cache for any provider with no lock entry.
export TF_PLUGIN_CACHE_MAY_BREAK_DEPENDENCY_LOCK_FILE=true
mkdir -p "$TF_PLUGIN_CACHE_DIR" && [ -w "$TF_PLUGIN_CACHE_DIR" ] \
  || { echo "ERROR provider cache $TF_PLUGIN_CACHE_DIR can't be created or written; set TF_PLUGIN_CACHE_DIR to a writable folder" >&2; exit 2; }

roots=("$@"); [ ${#roots[@]} -eq 0 ] && roots=(modules blueprints platform tenants)
list_dirs() {
  find "$@" -type f -name '*.tf' -not -path '*/.terraform/*' -not -path '*/tests/*' -not -path '*/examples/*' -print0 2>/dev/null \
    | xargs -0 -r -n1 dirname | sort -u
}
# Exit 2 when the folder list can't be built, so a failed analysis never reads as "nothing to check".
abort() { printf 'ERROR %s\n' "$1" >&2; exit 2; }
if [ "${roots[0]}" = "--changed" ]; then
  # Changed folders, the folders that call them, and the folders that read changed policies, templates or mocks.
  list=$(python3 scripts/affected.py "${roots[@]:1}") || abort "dependency analysis failed (scripts/affected.py ${roots[*]:1})"
else
  for r in "${roots[@]}"; do [ -d "$r" ] || abort "no such folder: $r"; done
  list=$(list_dirs "${roots[@]}") || abort "could not list Terraform folders under ${roots[*]}"
fi
mapfile -t dirs < <(printf '%s' "$list" | sed '/^$/d')
[ ${#dirs[@]} -eq 0 ] && echo "No Terraform folder affected."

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
