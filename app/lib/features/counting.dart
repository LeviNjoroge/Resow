/// "1 visit", "2 visits".
String count(int n, String one, [String? many]) =>
    '$n\u00A0${n == 1 ? one : many ?? '${one}s'}';

/// "Mary", "Mary and Peter", "Mary, Peter and James".
String listed(List<String> names) => names.length < 2
    ? names.join()
    : '${names.take(names.length - 1).join(', ')} and ${names.last}';

/// "Today", "Yesterday", "3 days ago".
String lastBackup(DateTime? at, DateTime now) {
  if (at == null) return 'Never';
  final local = at.toLocal();
  final days = DateTime.utc(
    now.year,
    now.month,
    now.day,
  ).difference(DateTime.utc(local.year, local.month, local.day)).inDays;
  return switch (days) {
    <= 0 => 'Today',
    1 => 'Yesterday',
    _ => '$days days ago',
  };
}
