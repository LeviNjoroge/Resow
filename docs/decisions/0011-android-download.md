# The Android app as a download

**Decided, 27 December 2026:** until Resow is in Google Play, the website offers the Android app as a file.

## How it works

1. The GitHub workflow **Android app for the website** builds and signs the app, and puts it in a GitHub release named `android-VERSION`.
2. It prints a block. Pasted into `website/src/site.config.mjs`, it switches the download on.
3. Each website build fetches that file and stops if the size or SHA-256 differs. Cloudflare then serves it from `/download/`, so people who install Resow never contact GitHub.

One file covers 32-bit and 64-bit phones. It is compressed inside to stay under Cloudflare's limit of 25 MiB for one file. Android 7 or later.

## The signing key

Android only installs an update that is signed with the same key. **If the key is lost, nobody can update: they must uninstall, which deletes their records.** If someone else gets it, they can make a false update.

Made once, on 28 December 2026, in the private session that built 1.0.0, and handed to the owner. The same command makes one on any computer:

```bash
keytool -genkeypair -keystore resow.jks -storetype PKCS12 -alias resow -keyalg RSA -keysize 4096 -validity 10000 -dname "CN=Resow"
```

- Keep the file and its password in two safe places, not in the same one, and never in Git.
- GitHub needs two repository secrets: `ANDROID_KEYSTORE_BASE64` (the file as base64 text) and `ANDROID_KEYSTORE_PASSWORD`.
- On a computer, `app/android/key.properties` (ignored by Git) holds `storeFile`, `storePassword` and `keyAlias=resow`. Without it, builds use the debug key and `-P website=true` refuses to build.

## Google Play later

Google lets a developer [hand over an existing key](https://support.google.com/googleplay/android-developer/answer/9842756?hl=en) when setting up Play App Signing. Choose that and not a key made by Google. Otherwise the app from Google Play cannot update the one from the website.

From 2027 Google [extends developer verification](https://developer.android.com/developer-verification) to all apps on certified Android phones worldwide, also apps from websites. Before it reaches Kenya, verify in the Play Console or the Android Developer Console. Google has not given a date for Kenya on that page.

## Each new version

1. Raise both numbers of `version` in `app/pubspec.yaml`. The one after `+` must always grow.
2. Merge, run the workflow on `main`, paste the block, merge again.

The app does not look for updates, because that would tell a server who uses Resow. The install page says so.

## Before the first download

- Fill in the blanks in the legal pages (`npm run check:launch`).
- Say in the privacy policy that the Android app can be downloaded from the website. `npm run check` refuses the download until it does.
- Try the finished file on real phones.
