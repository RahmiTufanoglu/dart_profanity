part 'words/de.dart';
part 'words/en.dart';
part 'words/es.dart';
part 'words/fr.dart';
part 'words/it.dart';
part 'words/nl.dart';
part 'words/pt.dart';
part 'words/tr.dart';

/// Supported language codes and dictionary mappings.
abstract final class Language {
  /// ISO 639-1 code for English.
  static const en = 'en';

  /// ISO 639-1 code for German.
  static const de = 'de';

  /// ISO 639-1 code for Spanish.
  static const es = 'es';

  /// ISO 639-1 code for French.
  static const fr = 'fr';

  /// ISO 639-1 code for Italian.
  static const it = 'it';

  /// ISO 639-1 code for Dutch.
  static const nl = 'nl';

  /// ISO 639-1 code for Portuguese.
  static const pt = 'pt';

  /// ISO 639-1 code for Turkish.
  static const tr = 'tr';

  /// All supported language codes.
  static const codes = <String>[en, de, es, fr, it, nl, pt, tr];

  /// Returns the profanity word list for [languageCode], or an empty list if
  /// unsupported.
  static List<String> wordsFor(String languageCode) => switch (languageCode) {
    en => _enWords,
    de => _deWords,
    es => _esWords,
    fr => _frWords,
    it => _itWords,
    nl => _nlWords,
    pt => _ptWords,
    tr => _trWords,
    _ => const [],
  };
}
