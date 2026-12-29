#!/bin/bash
# Install a built snap and check that MakeMKV starts. Needs no drive or key.
# usage: smoke-test.sh FILE.snap
set -euo pipefail
. "$(dirname "$0")/../../snap/local/upstream-versions"

sudo snap install --dangerous "$1"

# There is no disc, so makemkvcon exits with an error; its first lines matter.
out="$(timeout 120 snap run makemkv.makemkvcon -r --cache=1 info disc:9999 2>&1 || true)"
echo "$out"
grep -qF "MakeMKV v$BIN_VERSION " <<< "$out" || { echo "::error::makemkvcon did not start as v$BIN_VERSION"; exit 1; }

# The window can't open here, but every library it needs must be in the snap.
missing="$(snap run --shell makemkv.makemkv -c 'ldd "$SNAP/usr/bin/makemkv"' | grep 'not found' || true)"
[[ -z "$missing" ]] || { echo "::error::the GUI is missing libraries: $missing"; exit 1; }
echo "Smoke test passed."
