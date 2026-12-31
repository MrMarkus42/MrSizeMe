#!/bin/sh
# Updates Cargo.lock to the newest versions that are at least 14 days old
# (rule against hijacked or broken releases), then checks the result.
# Usage (in the project folder): scripts/update-deps.sh [DAYS]
set -eu
DAYS="${1:-14}"
UNTIL=$(date -u -d "$DAYS days ago" +%Y-%m-%dT%H:%M:%SZ)
# A fresh index: cargo's older local copy may lack the publish dates, and
# then the date limit is silently ignored.
FRESH=$(mktemp -d)
trap 'rm -rf "$FRESH"' EXIT
# --publish-time is not stable in cargo yet. The switch only affects this one
# command, which writes the lock file; the program is built without it.
CARGO_HOME="$FRESH" RUSTC_BOOTSTRAP=1 \
    cargo -Z unstable-options generate-lockfile --publish-time "$UNTIL"
python3 scripts/check-release-age.py --days "$DAYS"
