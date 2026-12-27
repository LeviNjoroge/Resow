# 0002: How the records are encrypted

27 December 2026.

**Android.** SQLite is built with [SQLite3MultipleCiphers](https://github.com/utelle/SQLite3MultipleCiphers) 2.x (MIT), as drift's documentation recommends. The setting is `hooks: user_defines: sqlite3: source: sqlite3mc` in `pubspec.yaml`. The cipher is ChaCha20-Poly1305, which also detects tampering and is fast on phones without AES hardware.

- The key is 256 random bits, made on the phone and used as it is. It is kept by `flutter_secure_storage`, wrapped by the Android keystore.
- `resetOnError` is **off**. It is on by default, and would answer a read error by erasing the key, and so every record. The key also has a storage space of its own, so clearing other secrets cannot touch it.
- Opening stops, and deletes nothing, if the cipher is missing, the key is missing or wrong, the file is not encrypted, or a newer version of the app wrote it. Each has its own `OpenProblem`.
- `synchronous = FULL`, so a save is on the disk before the screen says so. The faster setting can lose the last visit if the battery dies. It costs a few milliseconds.
- `secure_delete` is on, and the write-ahead log is emptied after a delete.
- Database errors quote the statement and its values. They are turned into errors that carry only a reason, before they leave this layer. Statement logging is off.

**A lost key means lost records.** This can happen if Android's keystore fails. Only a backup file helps, so Phase 5 comes before real people.

**Web.** Browsers have nowhere safe to keep a key, so the web records are **not encrypted**, and the app must never say that they are. `sqlite3.wasm` and `drift_worker.js` are served from our own address. `tool/web_database.sh` fetches them and checks their contents. The app refuses to open if the browser would forget the records, or if they are stored where the page cannot reach them.

The web host should send these two headers. Without them drift uses an older kind of browser storage, and a browser without shared workers can open only one tab.

```text
Cross-Origin-Opener-Policy: same-origin
Cross-Origin-Embedder-Policy: require-corp
```

**Backups by Android.** Cloud backup and phone-to-phone copying are both off, in the manifest and in `data_extraction_rules.xml`. A copied file would be useless anyway, because its key cannot leave the phone. Android 16 can also copy to an iPhone, but only into a matching iPhone app, and there is none. Add a rule if that changes.
