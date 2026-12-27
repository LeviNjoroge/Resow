# Pictures and voice notes

**Decision, 27 December 2026:** Pictures of people and voice notes are kept as bytes in a new `media` table inside the database, not as files beside it. This is schema version 2.

## Why

- **Encryption.** On Android the database is encrypted. A file beside it would need a second scheme and a second key.
- **Deleting.** A person, their notes, their picture and their recordings go in one step. Nothing can be left behind if the phone stops half way.
- **The web app.** A browser has no private folder that works the same way everywhere. It has the database.

## Limits

- A picture is made small before it is saved: 512 px on its longer side.
- One voice note is at most five minutes.

`voice_notes.file_name` and `people.avatar_value` hold the row's random name. `docs/BACKEND_SCHEMA.md` still describes files and is not changed yet.
