import '../censor/censor_bleep_type.dart';
import '../dictionary/language.dart';

/// Detects and censors profanity across configurable language dictionaries.
class Profanity({
  /// List of language codes used to build the profanity dictionary.
  /// Defaults to `[Language.en]`.
  final List<String> languages = const [Language.en],
}) {
  final _profanityList = [
    for (final code in languages)
      for (final word in Language.wordsFor(code)) word.toLowerCase().normalize,
  ];

  /// Checks if [word] contains any profanity term from the active dictionary.
  bool containsProfanity(String word) {
    final lowerWord = word.toLowerCase().normalize;
    return _profanityList.any(lowerWord.contains);
  }

  /// Censors profanity occurrences in [characters].
  ///
  /// Masking style can be customized with [bleepType] (e.g. asterisks or random characters)
  /// and [censorType] (masking the entire word or preserving the first letter).
  String censor(
    String characters, {
    CensorBleepType bleepType = .asterisk,
    CensorType censorType = .full,
  }) {
    return characters
        .split(' ')
        .map((word) {
          final normalized = word.toLowerCase().normalize;

          final matches =
              _profanityList.where(normalized.contains).toSet().toList()
                ..sort((a, b) => b.length.compareTo(a.length));

          if (matches.isEmpty) return word;

          final censored = matches.fold(
            normalized,
            (current, match) => CensorBleepType.censored(
              word: current,
              profanity: match,
              bleep: bleepType,
              censorType: censorType,
            ),
          );

          return [
            for (var i = 0; i < censored.length; i++)
              i < word.length && word[i] == word[i].toUpperCase()
                  ? censored[i].toUpperCase()
                  : censored[i],
          ].join();
        })
        .join(' ');
  }
}

extension on String {
  String get normalize => replaceAll(
    'ı',
    'i',
  ).replaceAll('ș', 's').replaceAll('ş', 's').replaceAll('ç', 'c');
}
