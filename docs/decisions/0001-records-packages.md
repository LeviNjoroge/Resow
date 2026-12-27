# 0001: Packages for the records

27 December 2026. All were checked on pub.dev on that day. Each supports Android and the web, or is used on one side only where noted, and none is marked discontinued.

| Package | Version | Released | Licence | Used for |
| --- | --- | --- | --- | --- |
| drift | 2.36.0 | 9 Dec 2026 | MIT | Tables, queries, migrations |
| drift_dev, build_runner | 2.36.0, 2.17.2 | 9 and 16 Dec 2026 | MIT, BSD-3 | Generating code. Not in the app |
| sqlite3 | 3.9.4 | 23 Dec 2026 | MIT | SQLite itself, in its encrypted build |
| flutter_secure_storage | 11.2.0 | 16 Sep 2026 | BSD-3 | The database key. Android only |
| flutter_timezone | 5.1.1 | 3 Oct 2026 | Apache-2.0 | The phone's IANA time zone |
| path_provider | 2.1.7 | 17 Dec 2026 | BSD-3 | The app's private folder. Android only |
| path | 1.9.1 | 17 Oct 2024 | BSD-3 | Joining file names. Kept by the Dart team |
| uuid | 4.7.0 | 9 Dec 2026 | MIT | Random IDs, set to use the secure random source |
| web | 1.1.2 | 23 Oct 2026 | BSD-3 | One browser lock. Web only |

Not used:

- `sqlcipher_flutter_libs` and `sqlite3_flutter_libs` have reached the end of their life. `sqlite3` 3.x now brings SQLite itself.
- `drift_flutter` would add both of those again, and hides the opening steps that must fail safely here.
- `clock`: a plain function is passed in instead.
