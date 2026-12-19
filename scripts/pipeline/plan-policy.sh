#!/usr/bin/env bash
# Runs the OPA guardrails against one `terraform show -json` plan. Exit 0 clean, 1 denied, 2 the policies couldn't be evaluated.
set -uo pipefail
cd "$(git rev-parse --show-toplevel)" || exit 2
plan=${1:?usage: plan-policy.sh <plan.json>}
eval_or_exit() { opa eval "$@" || { echo "ERROR opa could not evaluate the guardrails for $plan" >&2; exit 2; }; }
[ -r "$plan" ] || { echo "ERROR no plan at $plan" >&2; exit 2; }
eval_or_exit -f pretty -d policies/opa -i "$plan" 'data.guardrails.warn'
eval_or_exit -f pretty -d policies/opa -i "$plan" 'data.guardrails.deny'
denies=$(eval_or_exit -f raw -d policies/opa -i "$plan" 'count(data.guardrails.deny)') || exit 2
case "$denies" in
  0) exit 0 ;;
  '' | *[!0-9]*) echo "ERROR unexpected deny count: $denies" >&2; exit 2 ;;
  *) exit 1 ;;
esac
