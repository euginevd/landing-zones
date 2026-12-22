#!/usr/bin/env bash
# Policy tests (docs/spec/delivery.md, Testing):
#  1. OPA unit tests in policies/opa.
#  2. Every deliberately insecure sample plan in tests/policies/insecure/<cloud>/GR-xx.json must
#     be denied (or, for detective controls, flagged) with its own GR ID.
#  3. Every secure sample in tests/policies/secure/ must pass clean.
#  4. OPA request and placement policies against the request files.
#  5. Checkov, with the custom checks in policies/checkov, must fail the insecure Terraform in
#     tests/policies/insecure/terraform and pass the secure Terraform.
#  6. The plan gate (scripts/pipeline/plan-policy.sh), and no expired exceptions.
#  7. The Azure ALZ library: archetypes exist and the canary hierarchy mirrors the live one.
#  8. Sentinel detection rules and their samples (scripts/check-detections.py).
set -uo pipefail
cd "$(git rev-parse --show-toplevel)" || exit 1
fail=0
pass() { printf 'ok    %s\n' "$1"; }
bad() { printf 'FAIL  %s\n' "$1"; fail=1; }
# A negative test passes only if the tool ran, refused (exit 1, no traceback) and gave the expected reason.
expect_refused() {
  local label=$1 reason=$2 out rc; shift 2
  out=$("$@" 2>&1); rc=$?
  if [ $rc -eq 0 ]; then bad "$label: accepted"
  elif [ $rc -ne 1 ] || grep -q '^Traceback' <<<"$out"; then bad "$label: the tool failed (exit $rc), not a refusal"; printf '%s\n' "$out" | tail -3
  elif ! grep -qE "$reason" <<<"$out"; then bad "$label: refused, but not for: $reason"; printf '%s\n' "$out" | tail -3
  else return 0; fi
  return 1
}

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
  if checkov -d tests/policies/insecure/terraform --external-checks-dir policies/checkov --framework terraform --check CKV_LZ_1,CKV_LZ_3,CKV_LZ_5,CKV_LZ_6,CKV_LZ_7,CKV_LZ_9,CKV_AWS_62 --compact --quiet --skip-download >/tmp/checkov-insecure.log 2>&1; then
    bad "checkov passed the insecure Terraform"; cat /tmp/checkov-insecure.log
  else
    pass "checkov fails the insecure Terraform ($(grep -c 'FAILED for resource' /tmp/checkov-insecure.log) findings)"
    # Checkov skips a check it can't parse, so prove each one fired.
    for c in CKV_LZ_1 CKV_LZ_3 CKV_LZ_5 CKV_LZ_6 CKV_LZ_7 CKV_LZ_9 CKV_AWS_62; do grep -q "Check: $c:" /tmp/checkov-insecure.log || bad "$c did not catch the insecure Terraform"; done
  fi
  checkov -d tests/policies/secure/terraform --external-checks-dir policies/checkov --framework terraform --check CKV_LZ_1,CKV_LZ_3,CKV_LZ_5,CKV_LZ_6,CKV_LZ_7,CKV_LZ_9,CKV_AWS_62 --compact --quiet --skip-download >/tmp/checkov-secure.log 2>&1 \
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
exc_ok=1
for e in "EXC-0101-wildcard.yaml: scope must name" "EXC-0102-too-long.yaml: expires more than 12 months" "EXC-0103-no-security.yaml: approved_by needs platform and security"; do
  expect_refused "exceptions check, ${e%%:*}" "^$e" python3 scripts/check-exceptions.py --dir tests/policies/exceptions/bad || exc_ok=0
done
[ "$(ls tests/policies/exceptions/bad/EXC-*.yaml | wc -l)" -eq 3 ] || { exc_ok=0; bad "a bad exception sample has no expected reason in policy-test.sh"; }
[ $exc_ok -eq 1 ] && pass "exceptions check refuses all 3 bad samples, each for its own reason"

python3 scripts/check-capabilities.py >/tmp/caps.log 2>&1 && pass "$(cat /tmp/caps.log)" || { bad "tooling capabilities"; cat /tmp/caps.log; }
python3 scripts/check-controls.py >/tmp/controls.log 2>&1 && pass "$(cat /tmp/controls.log)" || { bad "control matrix"; cat /tmp/controls.log; }
python3 scripts/check-trust-boundaries.py >/tmp/trust.log 2>&1 && pass "$(cat /tmp/trust.log)" || { bad "trust boundaries"; cat /tmp/trust.log; }
python3 scripts/check-detections.py >/tmp/detections.log 2>&1 && pass "$(cat /tmp/detections.log)" || { bad "detection rules"; cat /tmp/detections.log; }
python3 tests/scripts/test_detections.py >/tmp/test-detections.log 2>&1 && pass "detection checker refuses broken rules and missed samples" || { bad "detection checker tests"; cat /tmp/test-detections.log; }
python3 scripts/readme-counts.py >/tmp/readme-counts.log 2>&1 && pass "$(cat /tmp/readme-counts.log)" || { bad "README test counts"; cat /tmp/readme-counts.log; }
wf_ok=1
wb=tests/policies/workflows/bad
expect_refused "trust boundary check, injection" 'expands \$\{\{ \}\} directly' python3 scripts/check-trust-boundaries.py $wb/injection.yml || wf_ok=0
expect_refused "trust boundary check, race" 'without a concurrency group' python3 scripts/check-trust-boundaries.py $wb/race.yml || wf_ok=0
expect_refused "trust boundary check, unpinned" "isn't pinned to a commit SHA" python3 scripts/check-trust-boundaries.py $wb/unpinned.yml || wf_ok=0
[ "$(ls $wb/*.yml | wc -l)" -eq 3 ] || { wf_ok=0; bad "a bad workflow sample has no expected reason in policy-test.sh"; }
[ $wf_ok -eq 1 ] && pass "trust boundary check refuses injection, racing deploys and unpinned actions"

python3 tests/scripts/test_check.py >/tmp/test-check.log 2>&1 && pass "check.sh fails on a bad base ref or missing folder" || { bad "check.sh regression tests"; cat /tmp/test-check.log; }

python3 scripts/azure/check-alz-lib.py >/tmp/alzlib.log 2>&1 && pass "azure ALZ library consistent, canary mirrors live" || { bad "azure ALZ library"; cat /tmp/alzlib.log; }

shopt -s nullglob
reqs=(requests/teams/*.yaml)
if [ ${#reqs[@]} -gt 0 ]; then
  python3 scripts/vend.py validate "${reqs[@]}" >/tmp/vend.log 2>&1 && pass "request files pass the v1 schema (${#reqs[@]})" || { bad "request schema"; cat /tmp/vend.log; }
  waves=(requests/migrations/*.yaml)
  [ ${#waves[@]} -gt 0 ] && { python3 scripts/vend.py validate "${waves[@]}" >/tmp/waves.log 2>&1 && pass "migration waves pass the v1 schema (${#waves[@]})" || { bad "migration schema"; cat /tmp/waves.log; }; }
  samples=(tests/requests/*.yaml)
  python3 scripts/vend.py validate "${samples[@]}" >/tmp/samples.log 2>&1 && pass "test requests for Azure and Google Cloud pass the v1 schema (${#samples[@]})" || { bad "test requests"; cat /tmp/samples.log; }
  for r in "${reqs[@]}" "${samples[@]}"; do
    python3 scripts/vend.py place "$r" >/tmp/place.log 2>&1 && pass "placement has no blocking rule: $r" || { bad "placement: $r"; cat /tmp/place.log; }
  done
  if [ -n "$(find tenants -name main.tf -print -quit 2>/dev/null)" ]; then
    python3 scripts/vend.py generate --check "${reqs[@]}" >/tmp/drift.log 2>&1 && pass "tenant folders match their requests" || { bad "tenant drift"; cat /tmp/drift.log; }
    vb=tests/policies/requests/bad
    v_ok=1
    expect_refused "misnamed request" "file must be named after spec/app" python3 scripts/vend.py validate $vb/name/aml.yaml || v_ok=0
    expect_refused "two requests for one app" "requested by more than one file" python3 scripts/vend.py validate tests/requests/frda.yaml $vb/override/frda.yaml || v_ok=0
    expect_refused "override with no reason" "record placement/overrideReason" python3 scripts/vend.py generate --check $vb/override/frda.yaml || v_ok=0
    expect_refused "ruled-out placement" "is ruled out" python3 scripts/vend.py generate --check $vb/ruled-out/amla.yaml || v_ok=0
    expect_refused "internet egress in the schema" "'egress' is not one of" python3 scripts/vend.py validate $vb/network/nete.yaml || v_ok=0
    expect_refused "on-prem without a VPC" "'vpc' is a required property" python3 scripts/vend.py validate $vb/network/neto.yaml || v_ok=0
    for f in $vb/network/{neta,nets}.yaml; do
      LZ_TODAY=2027-01-01 python3 scripts/vend.py validate "$f" >/dev/null 2>&1 || { v_ok=0; bad "$f should pass the schema and fail placement"; }
      expect_refused "placement of $f" "^- Network: " python3 scripts/vend.py place "$f" || v_ok=0
    done
    [ $v_ok -eq 1 ] && pass "vending refuses misnamed, duplicate, unexplained and ruled-out placements, and networks it can't build"
    python3 tests/scripts/test_change.py >/tmp/test-change.log 2>&1 && pass "prod applies wait for an authorised ServiceNow change" || { bad "change gate tests"; cat /tmp/test-change.log; }
    python3 tests/scripts/test_verify.py >/tmp/test-verify.log 2>&1 && pass "tenant verify passes good states and fails broken ones" || { bad "tenant verify tests"; cat /tmp/test-verify.log; }
    python3 tests/scripts/test_attestation.py >/tmp/test-att.log 2>&1 && pass "attestation is due yearly, escalates, and flags orphaned apps" || { bad "attestation tests"; cat /tmp/test-att.log; }
    python3 tests/scripts/test_vend.py >/tmp/test-vend.log 2>&1 && pass "vending encodes unsafe values and refuses malformed requests" || { bad "vending regression tests"; cat /tmp/test-vend.log; }
    python3 tests/scripts/test_retire.py >/tmp/test-retire.log 2>&1 && pass "closed environments leave the repo and a retired app is archived and reported to the CMDB" || { bad "retire tests"; cat /tmp/test-retire.log; }
    python3 tests/scripts/test_sandboxes.py >/tmp/test-sbx.log 2>&1 && pass "sandboxes need an expiry, past dates are refused, expired ones are decommissioned" || { bad "sandbox expiry tests"; cat /tmp/test-sbx.log; }
    python3 tests/scripts/test_custody.py >/tmp/test-custody.log 2>&1 && pass "evidence manifests verify, and fail after one changed byte or a rewritten hand-off" || { bad "custody tests"; cat /tmp/test-custody.log; }
  fi
fi

[ $fail -eq 0 ] && echo "All policy tests passed" || { echo "Policy tests failed"; exit 1; }
