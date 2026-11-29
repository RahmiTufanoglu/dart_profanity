import 'censor_bleep_type.dart';
import 'dictionary/language.dart';

/// Detects and censors profanity across configurable language dictionaries.
class Profanity({
  /// Language codes used to build the profanity dictionary.
  ///
  /// Defaults to `[Language.en]`.
  final List<String> languages = const [Language.en],
}) {
  final List<String> _profanityWords = {
    for (final code in languages.toSet())
      for (final word in Language.wordsFor(code)) word.toLowerCase().normalize,
  }.toList()..sort((a, b) => b.length.compareTo(a.length));

  /// Whether [word] contains any profanity term from the active dictionary.
  bool containsProfanity(String word) {
    if (word.isEmpty || _profanityWords.isEmpty) return false;
    final normalized = word.toLowerCase().normalize;
    return _profanityWords.any(normalized.contains);
  }

  /// Censors profanity occurrences in [characters].
  ///
  /// Masking style can be customized with [bleepType] and [censorType].
  String censor(
    String characters, {
    CensorBleepType bleepType = .asterisk,
    CensorType censorType = .full,
  }) {
    if (characters.isEmpty || _profanityWords.isEmpty) return characters;
    return characters
        .split(' ')
        .map((word) => _censorWord(word, bleepType, censorType))
        .join(' ');
  }

  String _censorWord(
    String word,
    CensorBleepType bleepType,
    CensorType censorType,
  ) {
    if (word.isEmpty) return word;

    final normalized = word.toLowerCase().normalize;
    var censored = normalized;
    var hasMatch = false;

    for (final profanity in _profanityWords) {
      if (normalized.contains(profanity) && censored.contains(profanity)) {
        hasMatch = true;
        censored = CensorBleepType.censored(
          word: censored,
          profanity: profanity,
          bleep: bleepType,
          censorType: censorType,
        );
      }
    }

    if (!hasMatch) return word;

    final buffer = StringBuffer();
    for (var i = 0; i < censored.length; i++) {
      if (i < word.length && censored[i] == normalized[i]) {
        buffer.write(word[i]);
      } else if (i < word.length && word[i] != word[i].toLowerCase()) {
        buffer.write(censored[i].toUpperCase());
      } else {
        buffer.write(censored[i]);
      }
    }
    return buffer.toString();
  }
}

extension on String {
  String get normalize => replaceAll(
    'ı',
    'i',
  ).replaceAll('ș', 's').replaceAll('ş', 's').replaceAll('ç', 'c');
}
