#!/usr/bin/env bash
# Fetches the two database files that the web app serves itself, at the versions
# in pubspec.lock. Run it after changing drift or sqlite3, check that the web app
# still opens, then update the two checksums below and commit the files.
set -euo pipefail
cd "$(dirname "$0")/.."

version() {
  awk -v name="  $1:" '$0 == name {on=1} on && /version:/ {gsub(/"/, "", $2); print $2; exit}' pubspec.lock
}
from=https://github.com/simolus3

curl -fsSL -o web/sqlite3.wasm \
  "$from/sqlite3.dart/releases/download/sqlite3-$(version sqlite3)/sqlite3.wasm"
curl -fsSL -o web/drift_worker.js \
  "$from/drift/releases/download/drift-$(version drift)/drift_worker.js"

# drift 2.36.0 and sqlite3 3.9.4
sha256sum -c - <<'SUMS'
fec1762150ee9d59a31c164b3b045fdf03f21e11420cb23c6ab174170e7918ca  web/sqlite3.wasm
cebb509de894b51b0d3afb424a4c7576de42f0b0929a2f9fa83711fc029ff46d  web/drift_worker.js
SUMS
