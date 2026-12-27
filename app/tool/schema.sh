#!/usr/bin/env bash
# Regenerates the database code and saves a copy of the schema for this version.
# Run it after every change to lib/core/data/database/tables.dart. Commit what
# it writes: drift_schemas/ is how a later version is tested against this one.
set -euo pipefail
cd "$(dirname "$0")/.."
dart run build_runner build
dart run drift_dev make-migrations
dart run drift_dev schema generate drift_schemas/resow test/data/migrations/resow/generated
# A template to fill in. test/data/migration_test.dart already covers it.
rm -f test/data/migrations/resow/migration_test.dart
dart format lib/core/data test/data
