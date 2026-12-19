#!/usr/bin/env bash
# Environments dev and prod; prod needs a required reviewer. NOT run during the bootstrap build.
set -euo pipefail
REPO=${REPO:-euginevd/landing-zones}
REVIEWER_ID=${REVIEWER_ID:?GitHub user ID of the prod reviewer}
gh api -X PUT "repos/$REPO/environments/dev" >/dev/null
gh api -X PUT "repos/$REPO/environments/prod" --input - >/dev/null <<JSON
{ "wait_timer": 0, "prevent_self_review": true,
  "reviewers": [ { "type": "User", "id": $REVIEWER_ID } ],
  "deployment_branch_policy": { "protected_branches": true, "custom_branch_policies": false } }
JSON
echo "Environments applied to $REPO"
