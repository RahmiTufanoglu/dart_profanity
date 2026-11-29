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
  static const String en = 'en';
  static const String de = 'de';
  static const String es = 'es';
  static const String fr = 'fr';
  static const String it = 'it';
  static const String nl = 'nl';
  static const String pt = 'pt';
  static const String tr = 'tr';

  /// All supported language codes.
  static const List<String> codes = [en, de, es, fr, it, nl, pt, tr];

  /// Returns the profanity word list for [languageCode], or an empty list if unsupported.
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
