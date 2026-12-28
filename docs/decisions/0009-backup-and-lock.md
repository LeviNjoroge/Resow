# Backup file and app lock

**Decision, 27 December 2026:** A backup is one file, locked with a passphrase through Argon2id and XChaCha20-Poly1305 from the `cryptography` package. The app lock is a four-number PIN kept as a slow, salted hash, with the phone's own fingerprint check as a shortcut.

## Packages

| Package | Licence | Why |
| --- | --- | --- |
| cryptography 2.9 | Apache 2.0 | Argon2id and XChaCha20-Poly1305 in plain Dart, so Android and the web app make the same bytes. Checked here against published answers |
| file_picker 13 | MIT | Saves through Android's own file screen and downloads in a browser. Needs no storage permission |
| share_plus 13 | BSD 3 | The share sheet |
| local_auth 3, flutter_secure_storage 11, shared_preferences 2 | BSD 3 | Fingerprint, the lock's hash, and small choices needed before the first frame. All but secure storage come from the Flutter team |

## The backup file, version 1

All numbers are big-endian. `app/test/data/backup_v1.py` makes such a file without any of Resow's code, and a test opens it. **Version 1 must never change meaning**, because people keep these files for years.

| Bytes | What |
| --- | --- |
| 0 to 7 | `RESOWBAK` |
| 8 to 9 | Version, 1 |
| 10 | Key method, 1 for Argon2id version 1.3 |
| 11 | Cipher, 1 for XChaCha20-Poly1305 |
| 12 to 15 | Argon2id memory in KiB |
| 16 to 19 | Argon2id passes |
| 20 to 23 | Argon2id lanes, always 1 |
| 24 to 39 | Salt, random |
| 40 to 55 | First 16 bytes of every nonce, random |
| 56 to 59 | Chunk size in bytes |
| 60 to 91 | HMAC-SHA256 of bytes 0 to 59 |
| 92 on | The content, in locked chunks |

- Argon2id turns the passphrase (UTF-8) and salt into 64 bytes. The first 32 are the cipher key and the last 32 the HMAC key.
- Each chunk but the last holds exactly the chunk size, followed by its 16-byte tag. The header (bytes 0 to 59) is authenticated with every chunk.
- A nonce is the 16 random bytes, the chunk's number in 7 bytes, then 1 for the last chunk and 0 for the others. So chunks cannot be moved, repeated or dropped, and a file cannot be cut short unnoticed.
- The HMAC is what tells "wrong passphrase" from "damaged file".

The content is a 4-byte length, that much JSON, then the pictures and recordings one after another. The JSON holds `format` (1), `schema` (the database version), `made_at`, `tables` (rows as the database keeps them), `deleted_people`, `settings` and `media` (name, size and times). A later version of Resow must still read older schemas.

**Not in it:** the `shares` table with its `manage_token`, the PIN, notification numbers and push details. Settings go in only if they are named in `_mayBackUp`, so a new secret cannot slip in by accident.

### Cost

64 MiB of memory and 3 passes, the second choice of RFC 9106. The numbers are in the file, so a later version can raise them. A file may ask for at most 256 MiB, 10 passes and 512 MiB in all. Anything more is refused before any work, so a hostile file cannot fill the memory.

Measured on the build machine, which was busy with other work:

| Work | Compiled Dart, as on Android | Headless Chrome |
| --- | --- | --- |
| Backup key, 64 MiB, 3 passes | About 0.6 s, worked out from the line below | 4.3 s |
| PIN, 19 MiB, 2 passes | 0.11 s | 0.9 s |
| Locking 2 MiB of content | About 0.07 s | 0.12 s |

No phone was available. A slow phone may need several times as long, perhaps 15 seconds for the backup key in its browser. That is bearable for something done once a month with words and a line that say what is happening.

On a phone the work runs away from the screen's thread. A browser has no second Dart thread, so the work is cut into pieces of a few milliseconds.

## Importing

- Everything is checked first: tables, columns, types, ids and links. Then one transaction stores all of it or none.
- **Add** goes by id. The newer `updated_at` wins. If one visit was edited on both sides, both versions are kept, and the last screen lists them.
- **Replace** deletes what is here first, after asking.
- People deleted or marked Do not call here are left out unless the reader chooses Bring back, one choice for all of them. Do not call marks and the list of deleted ids survive both ways. A newer Do not call in the backup also erases the notes here.
- A deleted visit has no trace, so an old backup can bring one back. People have a trace, as the schema says.
- Drafts are included. A draft already here wins. What was marked as left or shown in a draft is not: version 1 has no place for it, and an older Resow would refuse the file. Once the visit is saved, its items are in the backup like any others.

## App lock

- The PIN is hashed with Argon2id (19 MiB, 2 passes, the OWASP minimum) and a random salt. On Android the hash is in secure storage. Four numbers can be guessed quickly by someone who gets the hash out, so the phone's own lock remains the real protection.
- The fifth wrong try waits 30 seconds, then 1, 5 and 15 minutes, then an hour each time. The count is stored before the PIN is checked, so a restart does not help. Turning the clock back does not shorten a wait. Turning it forward does.
- It locks when Resow starts and after the chosen time out of sight. The screens underneath stay alive but hidden, so typed words are not lost.
- While a lock is set, Android's `FLAG_SECURE` keeps Resow out of the app switcher, screenshots and recordings. Without a lock, screenshots work as usual.
- If secure storage does not answer, Resow stays locked and offers to try again.
- **In a browser** the lock only hides the screen. The hash and the records are both within reach of someone who can use the browser's tools, and the screen says so.
- Suggested passphrase length is at least 10 letters. Nothing checks how good it is beyond that.
