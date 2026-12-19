#!/usr/bin/env bash
# Sets the repo's description, website, topics, visibility and features (intent.md 2.2).
# Safe to re-run. Needs a token with admin rights on the repo.
set -euo pipefail
REPO=${REPO:-euginevd/landing-zones}
gh api -X PATCH "repos/$REPO" \
  -f description="Terraform monorepo for secure-by-default multi-cloud landing zones across AWS, Azure and GCP, deployed by GitHub Actions. Ready for any workload, from web apps to AI agents. An ongoing reference, kept current." \
  -f homepage="https://bank.example.com" \
  -f visibility=public \
  -F has_wiki=false -F has_projects=false -F has_issues=true \
  -F allow_squash_merge=true -F allow_merge_commit=false -F allow_rebase_merge=false \
  -F delete_branch_on_merge=true >/dev/null
topics=(terraform landing-zone multi-cloud aws azure gcp ai-security cloud-security devsecops github-actions reference-architecture compliance-as-code)
args=(); for t in "${topics[@]}"; do args+=(-f "names[]=$t"); done
gh api -X PUT "repos/$REPO/topics" "${args[@]}" >/dev/null
echo "Configured $REPO. Upload docs/assets/social-preview.png under Settings > General > Social preview (no API for it)."
