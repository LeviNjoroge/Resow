const _titles = {
  'mama', 'baba', 'mzee', 'mr', 'mrs', 'ms', 'miss', 'dr', 'bibi', 'babu', //
};

final _isName = RegExp(r"^\p{Lu}[\p{L}'’.-]*$", unicode: true);

/// What to call someone in a sentence. "Mary" for "Mary Wanjiru" and for "Mary,
/// green door", but all of "Mama Njeri at the fruit stall" and "Blue gate",
/// where one word would say little.
String shortName(String name) {
  final start = name.split(',').first.trim();
  final words = start.split(RegExp(r'\s+'));
  final first = words.first.replaceAll('.', '').toLowerCase();
  if (words.length > 3 ||
      !words.every(_isName.hasMatch) ||
      _titles.contains(first)) {
    return start.isEmpty ? name.trim() : start;
  }
  return words.first;
}
