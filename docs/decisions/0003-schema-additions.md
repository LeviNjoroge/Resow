# 0003: Small additions to the phone schema

27 December 2026. `docs/BACKEND_SCHEMA.md` left these open.

| Addition | Why |
| --- | --- |
| Table `drafts` (one per person) | Closing Log visit keeps the words, even after a restart. Deleted with the person |
| Table `deleted_people` (id only) | The rule that only a random ID is kept. It has no dates |
| `people.name` may be empty only for Do not call | That status erases the name. The database refuses to keep any other detail on such a row |
| `planned_visits.nudge_minutes` empty | Means "use the setting" |
| Deleting a toolbox item that a visit used is refused | Otherwise tidying the toolbox would erase history |

**Formats.** Moments are UTC milliseconds. Days are `YYYY-MM-DD` and times are `HH:MM`, in local wall time, with the IANA zone beside them. `best_day` is 1 for Monday to 7 for Sunday. If the phone cannot name its zone, `Etc/Unknown` is stored, because a visit matters more than its zone.

**Undo.** What is needed to undo the last visit for each person is kept in memory, not in the database. Undo is offered for a few seconds, not after a restart. If it can no longer be exact, it fails and changes nothing.

**Changing the schema.** Raise `schemaVersion`, run `app/tool/schema.sh`, fill in `upgrade`, and commit `app/drift_schemas/`. The migration tests then cover every released version by themselves. An upgrade that fails part way leaves the old records as they were.
