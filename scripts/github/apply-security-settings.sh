#!/usr/bin/env bash
# Repo security settings (docs/standards/github.md). DEPENDABOT=0 leaves Dependabot alerts and updates as they are.
set -euo pipefail
REPO=${REPO:-euginevd/landing-zones}
gh api -X PATCH "repos/$REPO" --input - >/dev/null <<'JSON'
{ "security_and_analysis": {
    "secret_scanning": { "status": "enabled" },
    "secret_scanning_push_protection": { "status": "enabled" },
    "secret_scanning_non_provider_patterns": { "status": "enabled" },
    "secret_scanning_validity_checks": { "status": "enabled" } } }
JSON
if [ "${DEPENDABOT:-1}" = 1 ]; then
  gh api -X PUT "repos/$REPO/vulnerability-alerts" >/dev/null
  gh api -X PUT "repos/$REPO/automated-security-fixes" >/dev/null
fi
gh api -X PUT "repos/$REPO/private-vulnerability-reporting" >/dev/null
# Actions: read-only token, no PR approvals by Actions, only selected actions
gh api -X PUT "repos/$REPO/actions/permissions/workflow" -f default_workflow_permissions=read -F can_approve_pull_request_reviews=false >/dev/null
gh api -X PUT "repos/$REPO/actions/permissions" -F enabled=true -f allowed_actions=selected -F sha_pinning_required=true >/dev/null
gh api -X PUT "repos/$REPO/actions/permissions/selected-actions" --input "$(dirname "$0")/allowed-actions.json" >/dev/null
echo "Security settings applied to $REPO"
