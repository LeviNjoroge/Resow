// Builds the web app for release into build/web.
//
//   dart run tool/build_web.dart [-t dev/preview.dart]
//
// It builds, adds the fonts for emoji and other scripts so that they come from
// our own address and not from Google, then lists every file in sw.js so that
// the app opens without internet.
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';

/// Stored on the device at the first visit. The engine is not here: each
/// browser needs a different one, and sw.js keeps the one it used.
const _atStart = {
  'index.html',
  'flutter_bootstrap.js',
  'manifest.json',
  'favicon.svg',
  'sqlite3.wasm',
  'drift_worker.js',
  'assets/AssetManifest.bin.json',
  'assets/FontManifest.json',
  'assets/assets/fonts/Inter.ttf',
  'assets/assets/fonts/ResowEmoji.ttf',
};

Future<void> main(List<String> arguments) async {
  final flutter = Platform.environment['FLUTTER_ROOT'] ?? _flutterRoot();
  final build = await Process.start('$flutter/bin/flutter', [
    'build',
    'web',
    '--release',
    '--wasm',
    '--no-web-resources-cdn',
    ...arguments,
  ], mode: ProcessStartMode.inheritStdio);
  if (await build.exitCode != 0) exit(1);

  final out = Directory('build/web');
  await _addFonts(flutter, Directory('${out.path}/assets/fallback'));
  // Flutter's own worker does nothing now, and only confuses.
  final old = File('${out.path}/flutter_service_worker.js');
  if (old.existsSync()) old.deleteSync();
  _listFiles(out);
}

String _flutterRoot() {
  final found = Process.runSync('which', ['flutter']).stdout as String;
  return File(File(found.trim()).resolveSymbolicLinksSync()).parent.parent.path;
}

/// Copies the fonts at the paths this version of Flutter asks for.
Future<void> _addFonts(String flutter, Directory to) async {
  final source = File(
    '$flutter/engine/src/flutter/lib/web_ui/lib/src/engine/font_fallback_data.dart',
  ).readAsStringSync();
  final paths = [
    for (final match in RegExp(
      r"'([a-z0-9]+/v\d+/[\w.-]+\.woff2)'",
    ).allMatches(source))
      match[1]!,
  ];
  if (paths.length < 100) throw StateError('Flutter lists its fonts elsewhere');
  final store = Directory('.dart_tool/fallback_fonts');
  final client = HttpClient()..maxConnectionsPerHost = 16;
  final waiting = paths.toList();
  Future<void> work() async {
    while (waiting.isNotEmpty) {
      final path = waiting.removeLast();
      final kept = File('${store.path}/$path');
      if (!kept.existsSync()) {
        final bytes = await _download(
          client,
          'https://fonts.gstatic.com/s/$path',
        );
        kept.parent.createSync(recursive: true);
        kept.writeAsBytesSync(bytes);
      }
      final copy = File('${to.path}/$path');
      copy.parent.createSync(recursive: true);
      kept.copySync(copy.path);
    }
  }

  await Future.wait([for (var i = 0; i < 16; i++) work()]);
  client.close();
  stdout.writeln('${paths.length} fonts for emoji and other scripts');
}

Future<List<int>> _download(HttpClient client, String url) async {
  for (var left = 3; ; left--) {
    try {
      final answer = await (await client.getUrl(Uri.parse(url))).close();
      final bytes = [for (final part in await answer.toList()) ...part];
      if (answer.statusCode == 200 &&
          ascii.decode(bytes.sublist(0, 4)) == 'wOF2') {
        return bytes;
      }
      throw HttpException('${answer.statusCode}', uri: Uri.parse(url));
    } on IOException {
      if (left == 0) rethrow;
      await Future<void>.delayed(const Duration(seconds: 2));
    }
  }
}

void _listFiles(Directory out) {
  final files = <String, List<Object>>{};
  final all = out.listSync(recursive: true).whereType<File>().toList()
    ..sort((a, b) => a.path.compareTo(b.path));
  for (final file in all) {
    final path = file.path.substring(out.path.length + 1);
    if (path == 'sw.js' || path == '_headers' || path.endsWith('.symbols')) {
      continue;
    }
    final sum = sha256.convert(file.readAsBytesSync()).bytes;
    files[path] = [
      'sha256-${base64.encode(sum)}',
      if (_atStart.contains(path)) 1 else 0,
    ];
  }
  final missing = _atStart.difference(files.keys.toSet());
  if (missing.isNotEmpty) throw StateError('Not in the build: $missing');
  final page = File('${out.path}/index.html').readAsStringSync();
  final early = RegExp(r"^\s+\['([^']+)'", multiLine: true).allMatches(page);
  for (final path in early.map((match) => match[1]!)) {
    if (!files.containsKey(path)) {
      throw StateError('index.html asks early for $path, which is not there');
    }
  }
  if (early.length < 5) throw StateError('index.html asks for nothing early');
  final list = jsonEncode(files);
  final worker = File('${out.path}/sw.js');
  final text = worker
      .readAsStringSync()
      .replaceFirst(
        '{{version}}',
        '${sha256.convert(utf8.encode(list))}'.substring(0, 12),
      )
      .replaceFirst('const FILES = {};', 'const FILES = $list;');
  if (text.contains('{{') || !text.contains('sha256-')) {
    throw StateError('sw.js was not filled in');
  }
  worker.writeAsStringSync(text);
  stdout.writeln('${files.length} files listed in sw.js');
}
