#!/usr/bin/env bash
# Applies the main ruleset: switch on only when the owner says so. SOLO=1 drops the approval by a second person,
# so a single maintainer can still merge their own pull requests.
set -euo pipefail
REPO=${REPO:-euginevd/landing-zones}
dir=$(dirname "$0")
body=$(jq --argjson checks "$(jq 'del(._comment)' "$dir/required-checks.json")" \
  'if env.WITH_CHECKS == "1" then .rules += [$checks] else . end
  | if env.SOLO == "1" then (.rules[] | select(.type == "pull_request") | .parameters) += {
      required_approving_review_count: 0, require_code_owner_review: false, require_last_push_approval: false } else . end' "$dir/ruleset-main.json")
id=$(gh api "repos/$REPO/rulesets" --jq '.[] | select(.name=="main") | .id' || true)
if [ -n "$id" ]; then echo "$body" | gh api -X PUT "repos/$REPO/rulesets/$id" --input - >/dev/null
else echo "$body" | gh api -X POST "repos/$REPO/rulesets" --input - >/dev/null; fi
echo "Ruleset applied to $REPO (required checks: ${WITH_CHECKS:-0}, solo: ${SOLO:-0})"
