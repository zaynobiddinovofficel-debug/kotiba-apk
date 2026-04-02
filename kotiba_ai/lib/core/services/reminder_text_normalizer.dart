class ReminderTextNormalizer {
  static final List<MapEntry<RegExp, String>> _replacements = [
    MapEntry(RegExp(r"[ʻʼ`’]"), "'"),
    MapEntry(RegExp(r"\bbugn\b"), 'bugun'),
    MapEntry(RegExp(r"\bertg\b"), 'ertaga'),
    MapEntry(RegExp(r"\bkegin\b"), 'keyin'),
    MapEntry(RegExp(r"\bkeyn\b"), 'keyin'),
    MapEntry(RegExp(r"\bkegn\b"), 'keyin'),
    MapEntry(RegExp(r"\bso'ngi\b"), "so'ng"),
    MapEntry(RegExp(r"\bqngiroq\b"), "qo'ng'iroq"),
    MapEntry(RegExp(r"\bqongiroq\b"), "qo'ng'iroq"),
    MapEntry(RegExp(r"\bdoktr\b"), 'doktor'),
    MapEntry(RegExp(r"\bdocor\b"), 'doktor'),
    MapEntry(RegExp(r"\bkereda\b"), 'kerak'),
    MapEntry(RegExp(r"\bkere\b"), 'kerak'),
  ];

  String normalize(String input) {
    var text = input.trim().toLowerCase();
    for (final entry in _replacements) {
      text = text.replaceAll(entry.key, entry.value);
    }
    text = text.replaceAll(RegExp(r'\s+'), ' ').trim();
    return text;
  }

  String cleanupTitle(String input) {
    var title = normalize(input);
    title = title
        .replaceAll(RegExp(r"\b(eslatib qo'y|eslatib qoy|eslat|qo'y|qoy)\b"), ' ')
        .replaceAll(RegExp(r"\b(kerak|iltimos|menga|meni|mening|bo'ladi|bor)\b"), ' ')
        .replaceAll(RegExp(r"\b([a-z'`]+)ishni\b"), r'$1ish')
        .replaceAll(RegExp(r"\b([a-z'`]+)ishim\b"), r'$1ish')
        .replaceAll(RegExp(r"\b([a-z'`]+)ishga\b"), r'$1ish')
        .replaceAll(RegExp(r"\s+"), ' ')
        .trim();

    if (title.isEmpty) {
      return 'Eslatma';
    }

    return title[0].toUpperCase() + title.substring(1);
  }
}
