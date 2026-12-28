# 0004: The web app, offline and without Google

27 December 2026.

- **Offline.** `web/sw.js` keeps the app on the device after the first visit. `tool/build_web.dart` lists every file with its checksum, so two versions can never mix. A new version waits until every Resow tab is closed. Keeping starts a few seconds after the app opens, so that it does not slow down the first taps.
- **Emoji.** Browsers do not give their emoji to Flutter, which then fetches 700 KB for one leaf. `assets/fonts/ResowEmoji.ttf` (25 KB) has the ones Resow offers. Any other still comes from the larger files, on our own server.
- **Only the engine this browser needs** is kept, because each browser uses a different file.
- **WebAssembly first**, with JavaScript as the fallback for older browsers.
- **Fonts for emoji and other scripts.** Flutter fetches these from Google when someone types them, which tells Google something about what is typed. We serve the same files from our own address. They are downloaded when the app is built and are not in Git (about 38 MB on the host; a reader downloads only the few they need).
- **Inter is the only font loaded at the start.** The other three load when chosen.
- **Installed apps ask the browser not to clear records** when space runs short. The browser may still refuse.
