import 'de.dart';
import 'en.dart';
import 'es.dart';
import 'fr.dart';
import 'it.dart';
import 'nl.dart';
import 'pt.dart';
import 'tr.dart';

/// Supported language codes and dictionary mappings.
abstract final class Language {
  /// ISO 639-1 code for English.
  static const String en = 'en';

  /// ISO 639-1 code for German.
  static const String de = 'de';

  /// ISO 639-1 code for Spanish.
  static const String es = 'es';

  /// ISO 639-1 code for French.
  static const String fr = 'fr';

  /// ISO 639-1 code for Italian.
  static const String it = 'it';

  /// ISO 639-1 code for Dutch.
  static const String nl = 'nl';

  /// ISO 639-1 code for Portuguese.
  static const String pt = 'pt';

  /// ISO 639-1 code for Turkish.
  static const String tr = 'tr';

  /// All supported language codes.
  static const List<String> codes = [en, de, es, fr, it, nl, pt, tr];

  /// Returns the profanity word list for [languageCode], or an empty list if
  /// unsupported.
  static List<String> wordsFor(String languageCode) => switch (languageCode) {
    en => enWords,
    de => deWords,
    es => esWords,
    fr => frWords,
    it => itWords,
    nl => nlWords,
    pt => ptWords,
    tr => trWords,
    _ => const [],
  };
}
