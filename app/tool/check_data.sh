#!/usr/bin/env bash
# Checks the records layer. The tests run again in zones that change their
# clocks, skip a whole day or sit at the far ends of the calendar.
set -euo pipefail
cd "$(dirname "$0")/.."
dart format --output=none --set-exit-if-changed lib/core/data lib/core/security test/data
flutter analyze lib/core/data lib/core/security test/data
for zone in UTC America/New_York Pacific/Apia; do
  echo "Zone: $zone"
  TZ=$zone flutter test test/data
done
