#!/usr/bin/env bash
# Creates the cloud, type and step labels (docs/standards/github.md). Safe to re-run.
set -uo pipefail
REPO=${REPO:-euginevd/landing-zones}
mk() { gh api -X POST "repos/$REPO/labels" -f name="$1" -f color="$2" >/dev/null 2>&1 || gh api -X PATCH "repos/$REPO/labels/${1// /%20}" -f color="$2" >/dev/null; }
mk "cloud: aws" FF9900; mk "cloud: azure" 0078D4; mk "cloud: gcp" 34A853; mk "cloud: cross-cloud" 6F42C1
mk "type: build" 1D76DB; mk "type: change" C5DEF5; mk "type: bug" D73A4A; mk "type: exception" FBCA04; mk dependencies 0366D6
mk "step: repo" EDEDED; for i in $(seq -w 1 15); do mk "step: $i" EDEDED; done
