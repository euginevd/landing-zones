#!/usr/bin/env bash
# Applies the main ruleset. NOT run during the bootstrap build: switch on only when the owner says so.
set -euo pipefail
REPO=${REPO:-euginevd/landing-zones}
dir=$(dirname "$0")
body=$(jq --argjson checks "$(jq 'del(._comment)' "$dir/required-checks.json")" \
  'if env.WITH_CHECKS == "1" then .rules += [$checks] else . end' "$dir/ruleset-main.json")
id=$(gh api "repos/$REPO/rulesets" --jq '.[] | select(.name=="main") | .id' || true)
if [ -n "$id" ]; then echo "$body" | gh api -X PUT "repos/$REPO/rulesets/$id" --input - >/dev/null
else echo "$body" | gh api -X POST "repos/$REPO/rulesets" --input - >/dev/null; fi
echo "Ruleset applied to $REPO (required checks: ${WITH_CHECKS:-0})"
