/// Makes product titles searchable in a document store that only matches
/// whole values, such as Firestore.
///
/// Each product stores [field]: every substring of every word of its title,
/// lower-cased. "Leather Bag" stores "l", "le", …, "eat", …, "bag". A query
/// word then matches with a single `array-contains`, with the same meaning
/// as `ProductFilter`: every query word must appear somewhere in the title.
/// One word is matched by the database; the rest are checked on the page it
/// returns.
abstract final class ProductSearchIndex {
  static const String field = 'searchTerms';

  /// Longest substring stored. Longer query words are matched by their
  /// first [maxTermLength] characters, then checked in full.
  static const int maxTermLength = 20;

  /// The terms to store for a product titled [title].
  static List<String> termsFor(String title) {
    final terms = <String>{};
    for (final word in _words(title)) {
      for (var start = 0; start < word.length; start++) {
        final end = (start + maxTermLength).clamp(0, word.length);
        for (var stop = start + 1; stop <= end; stop++) {
          terms.add(word.substring(start, stop));
        }
      }
    }
    return terms.toList()..sort();
  }

  /// The term the database matches for [queryWords]: the longest word,
  /// as it is the most selective. `null` when there is nothing to search.
  static String? databaseTerm(List<String> queryWords) {
    if (queryWords.isEmpty) return null;
    final longest = queryWords.reduce((a, b) => b.length > a.length ? b : a);
    return longest.length > maxTermLength
        ? longest.substring(0, maxTermLength)
        : longest;
  }

  static Iterable<String> _words(String text) =>
      text.toLowerCase().split(RegExp(r'\s+')).where((word) => word.isNotEmpty);
}
