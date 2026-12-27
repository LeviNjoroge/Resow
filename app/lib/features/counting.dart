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

/// "Mary" for "Mary Wanjiru". Anything that may be a description, such as "Blue
/// gate", or that starts with a title, stays whole.
String firstName(String name) {
  final words = name.trim().split(RegExp(r'\s+'));
  final plain = RegExp(r'^\p{L}[\p{L}\p{M}’-]+$', unicode: true);
  bool capital(String word) => word[0] == word[0].toUpperCase();
  return words.length == 2 &&
          !_titles.contains(words.first.toLowerCase()) &&
          words.every((word) => plain.hasMatch(word) && capital(word))
      ? words.first
      : name.trim();
}

const _titles = {
  'mr', 'mrs', 'ms', 'miss', 'dr', 'mama', 'baba', 'mzee', //
  'brother', 'sister', 'uncle', 'aunt', 'auntie',
};
