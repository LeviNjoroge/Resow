#!/usr/bin/env bash
# Builds the web app where Flutter is not installed, such as at Cloudflare.
set -euo pipefail
cd "$(dirname "$0")/.."

version=3.50.4 # The same as in .github/workflows/android-download.yml.
sdk="${FLUTTER_SDK:-$HOME/flutter-$version}"
if [ ! -x "$sdk/bin/flutter" ]; then
  git clone -q --depth 1 --branch "$version" https://github.com/flutter/flutter "$sdk"
fi
export PATH="$sdk/bin:$PATH" FLUTTER_ROOT="$sdk"
flutter config --no-analytics >/dev/null
flutter pub get --enforce-lockfile

# None of these is secret: every browser that opens the app receives them.
# PUSH_PUBLIC_KEY belongs to a private key in Supabase's Vault: docs/decisions/0008-reminders-and-hour-goals.md.
dart run tool/build_web.dart "$@" \
  --dart-define=SUPABASE_URL=https://rnhnawucpnsrezxbwqzz.supabase.co \
  --dart-define=SUPABASE_PUBLISHABLE_KEY=sb_publishable_qheUT7G97S43l1jIslcX8Q_ImRHFQwK \
  --dart-define=PUSH_PUBLIC_KEY=BBXv7ZNGwhAIuVOCESLpVFlmP2-_Lc5H9V-VnQ2J6fSokNTca34btLLQ6S5MwqBuokArWE2xhlDJahTi774Dbww
