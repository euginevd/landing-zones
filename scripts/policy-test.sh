#!/usr/bin/env bash
# Policy tests (docs/intent.md 4.1):
#  1. OPA unit tests in policies/opa.
#  2. Every deliberately insecure sample plan in tests/policies/insecure/<cloud>/GR-xx.json must
#     be denied (or, for detective controls, flagged) with its own GR ID.
#  3. Every secure sample in tests/policies/secure/ must pass clean.
#  4. OPA request and placement policies against the request files.
#  5. Checkov, with the custom checks in policies/checkov, must fail the insecure Terraform in
#     tests/policies/insecure/terraform and pass the secure Terraform.
#  6. The plan gate (scripts/pipeline/plan-policy.sh), and no expired exceptions.
#  7. The Azure ALZ library: archetypes exist and the canary hierarchy mirrors the live one.
set -uo pipefail
cd "$(git rev-parse --show-toplevel)" || exit 1
fail=0
pass() { printf 'ok    %s\n' "$1"; }
bad() { printf 'FAIL  %s\n' "$1"; fail=1; }

opa version >/dev/null 2>&1 || { bad "opa can't run; every policy result below is meaningless"; echo "Policy tests failed"; exit 1; }
opa test policies/opa requests/placement -v >/tmp/opa-test.log 2>&1 && pass "opa unit tests ($(grep -c '^data\.' /tmp/opa-test.log || true) tests)" || { bad "opa unit tests"; cat /tmp/opa-test.log; }

for f in tests/policies/insecure/*/GR-*.json; do
  gr=$(basename "$f" .json)
  out=$(opa eval -f raw -d policies/opa -i "$f" 'count([m | m := data.guardrails.deny[_]; startswith(m, "'"$gr"'")])' 2>&1)
  wout=$(opa eval -f raw -d policies/opa -i "$f" 'count([m | m := data.guardrails.warn[_]; startswith(m, "'"$gr"'")])' 2>&1)
  if [ "${out:-0}" -gt 0 ] 2>/dev/null || [ "${wout:-0}" -gt 0 ] 2>/dev/null; then pass "$f blocked or flagged"; else bad "$f not caught by $gr ($out/$wout)"; fi
done

for f in tests/policies/secure/*.json; do
  out=$(opa eval -f raw -d policies/opa -i "$f" 'count(data.guardrails.deny) + count(data.guardrails.warn)')
  [ "$out" = "0" ] && pass "$f clean" || { bad "$f flagged"; opa eval -f pretty -d policies/opa -i "$f" 'data.guardrails'; }
done

if [ -d tests/policies/insecure/terraform ] && command -v checkov >/dev/null; then
  if checkov -d tests/policies/insecure/terraform --external-checks-dir policies/checkov --framework terraform --check CKV_LZ_1,CKV_LZ_3,CKV_LZ_7,CKV_LZ_9 --compact --quiet --skip-download >/tmp/checkov-insecure.log 2>&1; then
    bad "checkov passed the insecure Terraform"; cat /tmp/checkov-insecure.log
  else
    pass "checkov fails the insecure Terraform ($(grep -c 'FAILED for resource' /tmp/checkov-insecure.log) findings)"
    # Checkov skips a check it can't parse, so prove each one fired.
    for c in CKV_LZ_1 CKV_LZ_3 CKV_LZ_7 CKV_LZ_9; do grep -q "Check: $c:" /tmp/checkov-insecure.log || bad "$c did not catch the insecure Terraform"; done
  fi
  checkov -d tests/policies/secure/terraform --external-checks-dir policies/checkov --framework terraform --check CKV_LZ_1,CKV_LZ_3,CKV_LZ_7,CKV_LZ_9 --compact --quiet --skip-download >/tmp/checkov-secure.log 2>&1 \
    && pass "checkov passes the secure Terraform" || { bad "checkov failed the secure Terraform"; cat /tmp/checkov-secure.log; }
fi

# The same gate the plan and apply workflows run on a real plan.
gate_ok=1
for f in tests/policies/secure/*.json; do scripts/pipeline/plan-policy.sh "$f" >/dev/null 2>&1 || { gate_ok=0; bad "plan gate blocked $f"; }; done
# A denial is exit 1 naming GR-01; anything else (exit 0, or 2 when OPA can't run) fails the test.
for c in aws azure gcp; do
  out=$(scripts/pipeline/plan-policy.sh "tests/policies/insecure/$c/GR-01.json" 2>&1); rc=$?
  [ $rc -eq 1 ] && grep -q '"GR-01 ' <<<"$out" || { gate_ok=0; bad "plan gate did not deny $c GR-01 (exit $rc)"; printf '%s\n' "$out" | tail -5; }
done
broken=$(mktemp -d); printf '#!/bin/sh\nexit 1\n' >"$broken/opa"; chmod +x "$broken/opa"
gate_rc=0; PATH="$broken:$PATH" scripts/pipeline/plan-policy.sh tests/policies/insecure/aws/GR-01.json >/dev/null 2>&1 || gate_rc=$?
rm -rf "$broken"
[ $gate_rc -eq 2 ] || { gate_ok=0; bad "plan gate with a broken OPA exited $gate_rc, not 2"; }
[ $gate_ok -eq 1 ] && pass "plan gate blocks insecure plans and passes secure ones"

python3 scripts/check-exceptions.py >/tmp/exceptions.log 2>&1 && pass "$(cat /tmp/exceptions.log)" || { bad "exceptions register"; cat /tmp/exceptions.log; }
bad_exc=$(ls tests/policies/exceptions/bad/EXC-*.yaml | wc -l)
refused=$(python3 scripts/check-exceptions.py --dir tests/policies/exceptions/bad 2>&1 | grep -c '^EXC-')
[ "$refused" -eq "$bad_exc" ] && pass "exceptions check refuses all $bad_exc bad samples" || bad "exceptions check refused $refused of $bad_exc bad samples"

python3 scripts/check-capabilities.py >/tmp/caps.log 2>&1 && pass "$(cat /tmp/caps.log)" || { bad "tooling capabilities"; cat /tmp/caps.log; }
python3 scripts/check-controls.py >/tmp/controls.log 2>&1 && pass "$(cat /tmp/controls.log)" || { bad "control matrix"; cat /tmp/controls.log; }
python3 scripts/check-trust-boundaries.py >/tmp/trust.log 2>&1 && pass "$(cat /tmp/trust.log)" || { bad "trust boundaries"; cat /tmp/trust.log; }
wf_ok=1
for f in tests/policies/workflows/bad/*.yml; do python3 scripts/check-trust-boundaries.py "$f" >/dev/null 2>&1 && { wf_ok=0; bad "trust boundary check let $f through"; }; done
[ $wf_ok -eq 1 ] && pass "trust boundary check refuses injection, racing deploys and unpinned actions"

python3 tests/scripts/test_check.py >/tmp/test-check.log 2>&1 && pass "check.sh fails on a bad base ref or missing folder" || { bad "check.sh regression tests"; cat /tmp/test-check.log; }

python3 scripts/azure/check-alz-lib.py >/tmp/alzlib.log 2>&1 && pass "azure ALZ library consistent, canary mirrors live" || { bad "azure ALZ library"; cat /tmp/alzlib.log; }

shopt -s nullglob
reqs=(requests/teams/*.yaml)
if [ ${#reqs[@]} -gt 0 ]; then
  python3 scripts/vend.py validate "${reqs[@]}" >/tmp/vend.log 2>&1 && pass "request files pass the v1 schema (${#reqs[@]})" || { bad "request schema"; cat /tmp/vend.log; }
  waves=(requests/migrations/*.yaml)
  [ ${#waves[@]} -gt 0 ] && { python3 scripts/vend.py validate "${waves[@]}" >/tmp/waves.log 2>&1 && pass "migration waves pass the v1 schema (${#waves[@]})" || { bad "migration schema"; cat /tmp/waves.log; }; }
  for r in "${reqs[@]}"; do
    python3 scripts/vend.py place "$r" >/tmp/place.log 2>&1 && pass "placement has no blocking rule: $r" || { bad "placement: $r"; cat /tmp/place.log; }
  done
  if [ -n "$(find tenants -name main.tf -print -quit 2>/dev/null)" ]; then
    python3 scripts/vend.py generate --check "${reqs[@]}" >/tmp/drift.log 2>&1 && pass "tenant folders match their requests" || { bad "tenant drift"; cat /tmp/drift.log; }
    vb=tests/policies/requests/bad
    v_ok=1
    python3 scripts/vend.py validate $vb/name/*.yaml >/dev/null 2>&1 && { v_ok=0; bad "vending accepted a request not named after its app"; }
    python3 scripts/vend.py validate requests/teams/fraud-agents.yaml $vb/override/fraud-agents.yaml >/dev/null 2>&1 && { v_ok=0; bad "vending accepted two requests for one app"; }
    for f in $vb/override/*.yaml $vb/ruled-out/*.yaml; do python3 scripts/vend.py generate --check "$f" >/dev/null 2>&1 && { v_ok=0; bad "vending generated $f"; }; done
    for f in $vb/network/net-{egress,onprem}.yaml; do python3 scripts/vend.py validate "$f" >/dev/null 2>&1 && { v_ok=0; bad "the request schema accepted $f"; }; done
    for f in $vb/network/net-{azure,sandbox}.yaml; do
      python3 scripts/vend.py validate "$f" >/dev/null 2>&1 || { v_ok=0; bad "$f should pass the schema and fail placement"; }
      python3 scripts/vend.py place "$f" >/dev/null 2>&1 && { v_ok=0; bad "placement accepted $f"; }
    done
    [ $v_ok -eq 1 ] && pass "vending refuses misnamed, duplicate, unexplained and ruled-out placements, and networks it can't build"
    python3 tests/scripts/test_vend.py >/tmp/test-vend.log 2>&1 && pass "vending encodes unsafe values and refuses malformed requests" || { bad "vending regression tests"; cat /tmp/test-vend.log; }
  fi
fi

[ $fail -eq 0 ] && echo "All policy tests passed" || { echo "Policy tests failed"; exit 1; }
