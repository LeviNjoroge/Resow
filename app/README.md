# Resow, the app

One Flutter app for Android and the web. Records stay on the device.

## Check it

```bash
flutter analyze
```

```bash
flutter test
```

`tool/check_data.sh` runs the record tests again in three time zones.

## Build the web app

```bash
dart run tool/build_web.dart
```

Use this, never `flutter build web` alone: it also adds the fonts for emoji and other scripts, and the list that lets the app open without internet. The result is `build/web`. The host must send the headers in `web/_headers`.

## Look at it

- `dev/preview.dart`: any screen in any state, on invented people. The options are at the top of the file.
- `dev/trial.dart`: the real app and database, with three invented people added the first time.

Decisions are in `../docs/decisions/`.
