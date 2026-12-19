#!/usr/bin/env bash
# Deployment environments the plan and apply workflows use; each cloud's prod needs a required reviewer and only main can deploy.
# The cloud identities trust these names (00-bootstrap in each cloud). NOT run during the bootstrap build.
set -euo pipefail
REPO=${REPO:-euginevd/landing-zones}
REVIEWER_ID=${REVIEWER_ID:?GitHub user ID of the prod reviewer}
for env in dev aws-plan azure-plan gcp-plan; do
  gh api -X PUT "repos/$REPO/environments/$env" >/dev/null
done
for env in prod azure-prod gcp-prod; do
  gh api -X PUT "repos/$REPO/environments/$env" --input - >/dev/null <<JSON
{ "wait_timer": 0, "prevent_self_review": true,
  "reviewers": [ { "type": "User", "id": $REVIEWER_ID } ],
  "deployment_branch_policy": { "protected_branches": true, "custom_branch_policies": false } }
JSON
done
echo "Environments applied to $REPO"
