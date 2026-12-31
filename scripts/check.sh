#!/bin/sh
# The release gate: every check that must be green before a release.
# Usage (Linux, in the project folder): scripts/check.sh
# The checks run side by side; the full output is in target/check/*.txt.
set -u
OUT="target/check"
mkdir -p "$OUT"
rm -f "$OUT"/*.txt

run() { # name, command...
    name="$1"
    shift
    if "$@" > "$OUT/$name.txt" 2>&1; then echo "ok" > "$OUT/$name.result.txt"
    else echo "FAILED" > "$OUT/$name.result.txt"; fi
}
clippy() { cargo clippy --locked --all-targets --target "$1" --target-dir "target/check-$1" -- -D warnings; }
licences() {
    python3 scripts/check-licenses.py --target x86_64-unknown-linux-gnu \
        --target x86_64-pc-windows-gnu --target aarch64-apple-darwin
}
secrets() {
    command -v gitleaks > /dev/null || { echo "gitleaks is not installed"; return 1; }
    gitleaks git --redact --no-banner . && gitleaks dir --redact --no-banner src scripts docs tests packaging
}

run format cargo fmt --check &
run age python3 scripts/check-release-age.py &
run vulnerabilities cargo audit &
run licences licences &
run secrets secrets &
run clippy-linux clippy x86_64-unknown-linux-gnu &
run clippy-windows clippy x86_64-pc-windows-gnu &
run clippy-macos clippy aarch64-apple-darwin &
run tests cargo test --locked --no-fail-fast &
wait

bad=0
for f in "$OUT"/*.result.txt; do
    name=$(basename "$f" .result.txt)
    printf '%-16s %s\n' "$name" "$(cat "$f")"
    [ "$(cat "$f")" = "ok" ] || bad=1
done
grep -h "test result" "$OUT/tests.txt" | awk '{p+=$4; f+=$6} END {print "tests:", p, "passed,", f, "failed"}'
echo "Code analysis (CodeQL) runs on GitHub: workflow Security."
exit $bad
