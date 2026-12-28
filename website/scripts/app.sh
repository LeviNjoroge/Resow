#!/usr/bin/env bash
# Builds the web app and puts it in dist/app, after `npm run build`. If it fails, nothing is published and the site stays
# as it was.
set -euo pipefail
cd "$(dirname "$0")/../.."
bash app/tool/cloudflare_build.sh --base-href=/app/
mkdir -p website/dist/app
cp -r app/build/web/. website/dist/app/
# Only the root's _headers counts, and scripts/hosting.mjs put the app's rules there.
find website/dist/app \( -name _headers -o -name .last_build_id -o -name '*.symbols' -o -name '*.map' \) -type f -exec rm {} +
