#!/bin/sh
# Writes the list of all parts built into the program (SBOM, CycloneDX JSON),
# one file per system, to dist/.
# Usage (in the project folder): scripts/make-sbom.sh VERSION
# Needs: cargo install cargo-cyclonedx --locked
set -eu
VERSION="$1"
mkdir -p dist
for pair in linux-x86_64:x86_64-unknown-linux-gnu windows-x64:x86_64-pc-windows-msvc \
    macos-arm64:aarch64-apple-darwin macos-x64:x86_64-apple-darwin; do
    out="dist/MrSizeMe-$VERSION-${pair%%:*}.cdx.json"
    cargo cyclonedx --quiet --format json --target "${pair##*:}" --no-build-deps \
        --override-filename mrsizeme-sbom
    # The tool notes the folder of the build computer; that is nobody's business.
    python3 - mrsizeme-sbom.json "$out" "$VERSION" <<'PY'
import json, os, sys
src, out, version = sys.argv[1:]
text = open(src, encoding="utf-8").read().replace(os.getcwd(), "/mrsizeme")
os.remove(src)
bom = json.loads(text)
main = bom["metadata"]["component"]
if main["name"] != "mrsizeme" or main["version"] != version:
    sys.exit(f"SBOM is for {main['name']} {main['version']}, expected mrsizeme {version}")
if len(bom.get("components", [])) < 50:
    sys.exit("SBOM lists too few parts")
if os.path.expanduser("~") in text:
    sys.exit("SBOM contains the home folder")
with open(out, "w", encoding="utf-8") as f:
    json.dump(bom, f, indent=1)
print(f"{out}: {len(bom['components'])} parts")
PY
done
