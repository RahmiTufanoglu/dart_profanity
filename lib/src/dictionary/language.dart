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
  /// English language code.
  static const en = 'en';

  /// German language code.
  static const de = 'de';

  /// Spanish language code.
  static const es = 'es';

  /// French language code.
  static const fr = 'fr';

  /// Italian language code.
  static const it = 'it';

  /// Dutch language code.
  static const nl = 'nl';

  /// Portuguese language code.
  static const pt = 'pt';

  /// Turkish language code.
  static const tr = 'tr';

  /// List of supported language codes.
  static const codes = [en, de, es, fr, it, nl, pt, tr];

  static const _dictionaries = <String, List<String>>{
    en: En.list,
    de: De.list,
    es: Es.list,
    fr: Fr.list,
    it: It.list,
    nl: Nl.list,
    pt: Pt.list,
    tr: Tr.list,
  };

  /// Returns the profanity word list for the given [languageCode],
  /// or an empty list if unsupported.
  static List<String> wordsFor(String languageCode) =>
      _dictionaries[languageCode] ?? const [];
}
