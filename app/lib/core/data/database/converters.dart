import 'package:drift/drift.dart';

/// A moment, stored as whole milliseconds since 1970 in UTC so that "newest
/// wins" comparisons are plain number comparisons.
class UtcMillis extends TypeConverter<DateTime, int> {
  const UtcMillis();

  @override
  DateTime fromSql(int fromDb) =>
      DateTime.fromMillisecondsSinceEpoch(fromDb, isUtc: true);

  @override
  int toSql(DateTime value) => value.toUtc().millisecondsSinceEpoch;
}

/// `notHome` in Dart is `not_home` in the database and in backups.
String wireName(Enum value) => value.name.replaceAllMapped(
  RegExp('[A-Z]'),
  (m) => '_${m[0]!.toLowerCase()}',
);

class WireEnum<T extends Enum> extends TypeConverter<T, String> {
  const WireEnum(this.values);
  final List<T> values;

  @override
  T fromSql(String fromDb) => values.firstWhere((v) => wireName(v) == fromDb);

  @override
  String toSql(T value) => wireName(value);
}
