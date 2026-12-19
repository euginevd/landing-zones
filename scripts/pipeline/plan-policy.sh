#!/usr/bin/env bash
# Runs the OPA guardrails against one `terraform show -json` plan. Denies fail; warnings are printed.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
plan=${1:?usage: plan-policy.sh <plan.json>}
opa eval -f pretty -d policies/opa -i "$plan" 'data.guardrails.warn'
opa eval -f pretty -d policies/opa -i "$plan" 'data.guardrails.deny'
[ "$(opa eval -f raw -d policies/opa -i "$plan" 'count(data.guardrails.deny)')" = "0" ]
