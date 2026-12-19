#!/usr/bin/env bash
# commit-msg hook: refuses commit messages that carry AI attribution trailers.
set -euo pipefail
msg_file=${1:?commit message file}
if grep -Eiq '^(co-authored-by:.*(claude|copilot|anthropic|openai|gpt|noreply@anthropic\.com))|generated (with|by) (claude|copilot|chatgpt)' "$msg_file"; then
  echo "Commit message carries AI attribution. Remove it; the agent identity on the PR is the record." >&2
  exit 1
fi
