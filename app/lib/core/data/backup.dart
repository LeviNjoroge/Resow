import 'dart:convert';
import 'dart:typed_data';

/// Everything a backup holds, before it is locked. Rows are kept as the
/// database keeps them, so nothing is lost on the way.
class BackupContent {
  const BackupContent({
    required this.schema,
    required this.madeAt,
    required this.tables,
    required this.deletedPeople,
    required this.settings,
    required this.media,
  });

  /// The database version the rows belong to.
  final int schema;
  final DateTime madeAt;
  final Map<String, List<Map<String, Object?>>> tables;
  final Set<String> deletedPeople;
  final Map<String, String> settings;
  final Map<String, MediaFile> media;
}

typedef MediaFile = ({Uint8List bytes, int createdAt, int updatedAt});

/// What someone sees before they choose what to do with a backup.
class BackupSummary {
  const BackupSummary({
    required this.people,
    required this.visits,
    required this.recordings,
    required this.heldBack,
    required this.peopleHere,
  });

  final int people;
  final int visits;
  final int recordings;

  /// People in the backup who were deleted or marked Do not call here.
  final int heldBack;

  /// Who would be deleted by replacing.
  final int peopleHere;
}

/// A visit that was changed both here and in the backup. Both are kept.
typedef TwiceEdited = ({String personId, String name, DateTime happenedAt});

class ImportResult {
  const ImportResult({required this.newPeople, required this.twiceEdited});

  final int newPeople;
  final List<TwiceEdited> twiceEdited;
}

/// The file opened, but what is inside does not make sense. [newer] when a
/// later version of Resow made it.
class BadBackup implements Exception {
  const BadBackup({this.newer = false});
  final bool newer;
}

const _format = 1;

/// A 4-byte length, that much JSON, then the pictures and recordings one after
/// the other in the order the JSON lists them.
Uint8List encodeBackup(BackupContent content) {
  final json = utf8.encode(
    jsonEncode({
      'format': _format,
      'schema': content.schema,
      'made_at': content.madeAt.toUtc().toIso8601String(),
      'tables': content.tables,
      'deleted_people': content.deletedPeople.toList(),
      'settings': content.settings,
      'media': [
        for (final MapEntry(key: name, value: file) in content.media.entries)
          {
            'name': name,
            'size': file.bytes.length,
            'created_at': file.createdAt,
            'updated_at': file.updatedAt,
          },
      ],
    }),
  );
  final media = content.media.values.map((file) => file.bytes);
  final out = Uint8List(
    media.fold(4 + json.length, (size, bytes) => size + bytes.length),
  );
  ByteData.sublistView(out).setUint32(0, json.length);
  out.setAll(4, json);
  var at = 4 + json.length;
  for (final bytes in media) {
    out.setAll(at, bytes);
    at += bytes.length;
  }
  return out;
}

/// Reads the shape. What each row may hold is checked against the database
/// before anything is stored.
BackupContent decodeBackup(Uint8List bytes) {
  try {
    final end = 4 + ByteData.sublistView(bytes).getUint32(0);
    final json = jsonDecode(
      utf8.decode(Uint8List.sublistView(bytes, 4, end)),
    ) as Map<String, Object?>;
    if (json['format']! as int > _format) throw const BadBackup(newer: true);

    var at = end;
    final media = <String, MediaFile>{};
    for (final item in (json['media']! as List).cast<Map<String, Object?>>()) {
      final size = item['size']! as int;
      final name = item['name']! as String;
      if (size < 0 || !_mediaName.hasMatch(name) || media.containsKey(name)) {
        throw const BadBackup();
      }
      media[name] = (
        bytes: Uint8List.sublistView(bytes, at, at + size),
        createdAt: item['created_at']! as int,
        updatedAt: item['updated_at']! as int,
      );
      at += size;
    }
    if (at != bytes.length) throw const BadBackup();

    return BackupContent(
      schema: json['schema']! as int,
      madeAt: DateTime.parse(json['made_at']! as String),
      tables: {
        for (final MapEntry(:key, :value)
            in (json['tables']! as Map<String, Object?>).entries)
          key: (value! as List).cast<Map<String, Object?>>().toList(),
      },
      deletedPeople: (json['deleted_people']! as List).cast<String>().toSet(),
      settings: (json['settings']! as Map).cast<String, String>(),
      media: media,
    );
  } on BadBackup {
    rethrow;
  } on Object {
    // Never the detail: it could hold someone's name.
    throw const BadBackup();
  }
}

final _mediaName = RegExp(r'^[A-Za-z0-9._-]{1,200}$');
